extends Node

signal _initialization_finished(soundboard: String)

var soundboard_dir: String = "/home/eclipseofmoths/Documents/Streaming/soundboard"
var template_name: String = "00 - Template"
var fallback_name: String = "00 - Default"
var default_chat_sounds_name: String = "00 - Default - Chat Sounds"
var new_viewer_default_chat_sounds: PackedStringArray = ["Half Life", "Half Life 2", "Quake"]

var _soundboards: Dictionary[String, Dictionary] = {}
var _initialized: Dictionary[String, bool] = {}
# First time threading, baby. Holy shit everything loads so fast now. 
var _threads: Array[Thread] = []
var _mutex: Mutex = Mutex.new()
var _load_progress: Dictionary[String, Dictionary] = {}


func _enter_tree() -> void:
	for i in 12:
		_threads.append(Thread.new())


func _ready() -> void:
	# Check if the template folder exists before we continue with the loading process.
	# Important as the folders with the template folder will be used to determine what to load
	# from each soundboard folder.
	var template_exists: bool = DirAccess.dir_exists_absolute(soundboard_dir.path_join(template_name))
	
	if not template_exists:
		printerr("SoundboardLoader: could not find template %s at %s, aborting load..." % [template_name, soundboard_dir])
		return
	
	var dir: DirAccess = DirAccess.open(soundboard_dir)
	dir.include_hidden = false
	dir.include_navigational = false
	dir.list_dir_begin()
	
	var template_categories: PackedStringArray = dir.get_directories_at(soundboard_dir.path_join(template_name))
	var soundboard_categories: Dictionary[String, Array] = {}
	var file: String = dir.get_next()
	
	while not file.is_empty():
		var exceptions: Array[bool] = [
			not file.get_extension().is_empty(),
			file == template_name,
			file == "_initialized"
		]
		
		if true in exceptions:
			file = dir.get_next()
			continue
		
		var soundboard_folders: PackedStringArray = DirAccess.get_directories_at(soundboard_dir.path_join(file))
		
		for folder in soundboard_folders:
			# Add an exception for default and default chat sounds.
			if not file == default_chat_sounds_name or file == fallback_name:
				if not template_categories.has(folder):
					continue
			
			soundboard_categories[folder] = []
		
		_soundboards[file] = soundboard_categories.duplicate_deep()
		_initialized[file] = false
		soundboard_categories.clear()
		file = dir.get_next()
	
	_initialize_sounds(fallback_name)
	_initialize_sounds(default_chat_sounds_name)


func _exit_tree() -> void:
	for i in _threads:
		if i.is_alive():
			i.wait_to_finish()



func _initialize_sounds(from: String) -> void:
	if not _soundboards.get(from):
		printerr("SoundboardLoader: soundboard %s does not exist, aborting initialization...")
		return
	
	if _initialized[from]:
		print("SoundboardLoader: soundboard %s already initialized, aborting initialization...")
		return
	
	var soundboard_folder_exists: bool = DirAccess.dir_exists_absolute(soundboard_dir.path_join(from))
	
	if not soundboard_folder_exists:
		printerr("SoundboardLoader: could not access soundboard folder %s at %s, aborting initialization..." % [from, soundboard_dir])
		return
	
	var soundboard_categories: PackedStringArray = _soundboards[from].keys()
	_load_progress[from] = {}
	
	for category in soundboard_categories:
		if category == "_initialized":
			continue
		
		_load_progress[from][category] = false
		
		while not _get_next_available_thread():
			await get_tree().process_frame
		
		_get_next_available_thread().start(_thread_load_sounds.bind(from, category))
	



func _thread_load_sounds(from: String, category: String) -> void:
	var category_sounds: PackedStringArray = DirAccess.get_files_at(soundboard_dir.path_join(from).path_join(category))
	
	if category_sounds.is_empty():
		print("SoundboardLoader: category %s in %s returned empty." % [category, from])
		_mutex.lock()
		_load_progress[from][category] = true
		_mutex.unlock()
		return
	
	for sound in category_sounds:
		var loaded_sound: AudioStream = null
		var full_path: String = soundboard_dir.path_join(from).path_join(category).path_join(sound)
		
		match sound.get_extension():
			"ogg":
				loaded_sound = AudioStreamOggVorbis.load_from_file(full_path)
			"mp3":
				loaded_sound = AudioStreamMP3.load_from_file(full_path)
			"wav":
				loaded_sound = AudioStreamWAV.load_from_file(full_path)
			_:
				print("SoundboardLoader: skipping over unsupported file %s." % [sound])
				continue
		
		_mutex.lock()
		_soundboards[from][category].append(loaded_sound)
		_mutex.unlock()
	
	_mutex.lock()
	_load_progress[from][category] = true
	print(_load_progress)
	_mutex.unlock()
	
	if not false in _load_progress[from].values():
		_mutex.lock()
		_load_progress.erase(from)
		_initialized[from] = true
		print("SoundboardLoader: soundboard %s successfully initialized!" % [from])
		_mutex.unlock()
		call_deferred("emit_signal", "_initialization_finished", from)


func _get_next_available_thread() -> Thread:
	for i in _threads:
		if not i.is_started():
			return i
	
	return null



func get_default_chat_sounds(from: String) -> Array:
	if not _soundboards.has(default_chat_sounds_name):
		print("SoundboardLoader: default chat sounds folder %s does not exist, returning empty..." % [default_chat_sounds_name])
		return []
	
	if not _soundboards[default_chat_sounds_name].has(from):
		print("SoundboardLoader: chat sounds category %s does not exist, returning empty..." % [from])
		return []
	
	return _soundboards[default_chat_sounds_name][from]


func get_soundboard_sounds(from: String) -> Dictionary[String, Array]:
	if from == default_chat_sounds_name:
		print("SoundboardLoader: cannot use get_soundboard_sounds to retrieve default chat sounds. ",
				"Use get_default_chat_sounds instead. Returning empty...")
		return {}
	
	if not _soundboards.has(from):
		print("SoundboardLoader: soundboard %s does not exist, returning empty..." % from)
		return {}
	
	if _initialized[from] == false:
		if not _load_progress.has(from):
			print("SoundboardLoader: soundboard %s accessed for the first time, initializing..." % from)
			_initialize_sounds(from)
		
		var _is_soundboard_init_finished: bool = await _initialization_finished == from
		
		while not _is_soundboard_init_finished:
			_is_soundboard_init_finished = await _initialization_finished == from
	
	return _soundboards[from]
