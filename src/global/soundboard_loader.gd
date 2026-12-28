extends Node

signal _initialization_finished(soundboard: String)
signal reloaded

var soundboard_dir: String = "/home/ihkhor/Documents/Streaming/"
var template_name: String = "00 - Template"
var fallback_name: String = "00 - Default"
var global_name: String = "00 - Global"
var default_chat_sounds_name: String = "00 - Default - Chat Sounds"

var _default_chat_sounds: PackedStringArray = ["HL1", "HL2", "Quake"]
var _soundboards: Dictionary[String, Dictionary] = {}
var _initialized: Dictionary[String, bool] = {}
# First time threading, baby. Holy shit everything loads so fast now. 
var _threads: Array[Thread] = []
var _mutex: Mutex = Mutex.new()
var _semaphore: Semaphore = Semaphore.new()
var _load_queue: Dictionary[String, Array] = {}



func _enter_tree() -> void:
	for i in 4:
		var new_thread: Thread = Thread.new()
		
		_threads.append(new_thread)
		new_thread.start(_thread_load_sounds)


func _ready() -> void:
	reload_dir()



func _process(_delta: float) -> void:
	await get_tree().create_timer(0.5).timeout
	
	for soundboard in _load_queue:
		if _load_queue[soundboard].is_empty():
			_load_queue.erase(soundboard)
			_initialized[soundboard] = true
			call_deferred("emit_signal", "_initialization_finished", soundboard)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		for i in _threads:
			_semaphore.post()
		
		for i in _threads:
			i.wait_to_finish()



func _initialize_sounds(from: String) -> void:
	if not _soundboards.get(from):
		printerr("SoundboardLoader[", OS.get_thread_caller_id(), "]: soundboard %s does not exist, aborting initialization...")
		return
	
	if _initialized[from]:
		print("SoundboardLoader[", OS.get_thread_caller_id(), "]: soundboard %s already initialized, aborting initialization...")
		return
	
	var soundboard_folder_exists: bool = DirAccess.dir_exists_absolute(soundboard_dir.path_join(from))
	
	if not soundboard_folder_exists:
		printerr("SoundboardLoader[", OS.get_thread_caller_id(), "]: could not access soundboard folder %s at %s, aborting initialization..." % [from, soundboard_dir])
		return
	
	var soundboard_categories: PackedStringArray = _soundboards[from].keys()
	_mutex.lock()
	_load_queue[from] = soundboard_categories
	_mutex.unlock()
	
	for i in _threads.size():
		_semaphore.post()



func _thread_load_sounds() -> void:
	print("SoundboardLoader[", OS.get_thread_caller_id(), "]: started.")
	
	while true:
		if is_queued_for_deletion():
			print("SoundboardLoader[", OS.get_thread_caller_id(), "]: exiting...")
			break
		
		_mutex.lock()
		var load_dict: Dictionary = _thread_progress_queue()
		_mutex.unlock()
		
		if load_dict.is_empty():
			print("SoundboardLoader[", OS.get_thread_caller_id(), "]: waiting for more to load.")
			_semaphore.wait()
			print("SoundboardLoader[", OS.get_thread_caller_id(), "]: resumed.")
			continue
		
		var category_sounds: PackedStringArray = DirAccess.get_files_at(soundboard_dir.path_join(load_dict.soundboard).path_join(load_dict.category))
		
		if category_sounds.is_empty():
			print("SoundboardLoader[", OS.get_thread_caller_id(), "]: category %s in %s returned empty." % [load_dict.category, load_dict.soundboard])
			continue
		
		for sound in category_sounds:
			var loaded_sound: AudioStream = null
			var full_path: String = soundboard_dir.path_join(load_dict.soundboard).path_join(load_dict.category).path_join(sound)
			
			match sound.get_extension():
				var ext when ext.matchn("ogg"):
					loaded_sound = AudioStreamOggVorbis.load_from_file(full_path)
				var ext when ext.matchn("mp3"):
					loaded_sound = AudioStreamMP3.load_from_file(full_path)
				var ext when ext.matchn("wav"):
					loaded_sound = AudioStreamWAV.load_from_file(full_path, {
						"edit/normalize": true
					})
				_:
					print("SoundboardLoader[", OS.get_thread_caller_id(), "]: skipping over unsupported file %s." % [sound])
					continue
			
			_mutex.lock()
			_soundboards[load_dict.soundboard][load_dict.category].append(loaded_sound)
			_mutex.unlock()
		
		print("SoundboardLoader[", OS.get_thread_caller_id(), "]: ", load_dict.category, " in ", load_dict.soundboard, " loaded successfully.")




func _thread_progress_queue() -> Dictionary:
	if _load_queue.is_empty():
		return {}
	
	var soundboard_to_load: String = _load_queue.keys().front()
	var category_to_load: String = ""
	
	if _load_queue[soundboard_to_load].is_empty():
		return {}
	
	_mutex.lock()
	category_to_load = _load_queue[soundboard_to_load].pop_front()
	_mutex.unlock()
	return {soundboard = soundboard_to_load, category = category_to_load}



func reload_dir() -> void:
	# Check if the template folder exists before we continue with the loading process.
	# Important as the folders with the template folder will be used to determine what to load
	# from each soundboard folder.
	var template_exists: bool = DirAccess.dir_exists_absolute(soundboard_dir.path_join(template_name))
	
	if not template_exists:
		printerr("SoundboardLoader[", OS.get_thread_caller_id(), "]: could not find template %s at %s, aborting load..." % [template_name, soundboard_dir])
		return
	
	var dir: DirAccess = DirAccess.open(soundboard_dir)
	dir.include_hidden = false
	dir.include_navigational = false
	dir.list_dir_begin()
	_soundboards.clear()
	_initialized.clear()
	
	var template_categories: PackedStringArray = DirAccess.get_directories_at(soundboard_dir.path_join(template_name))
	var soundboard_categories: Dictionary[String, Array] = {}
	var file: String = dir.get_next()
	
	while not file.is_empty():
		var file_exceptions: Array[bool] = [
			not file.get_extension().is_empty(),
			file == template_name,
		]
		
		if true in file_exceptions:
			file = dir.get_next()
			continue
		
		var soundboard_folders: PackedStringArray = DirAccess.get_directories_at(soundboard_dir.path_join(file))
		
		for folder in soundboard_folders:
			var soundboard_exceptions: Array[bool] = [
				file == default_chat_sounds_name,
				file == fallback_name,
				file == global_name
			]
			
			if not true in soundboard_exceptions:
				if not template_categories.has(folder):
					continue
			
			soundboard_categories[folder] = []
		
		_soundboards[file] = soundboard_categories.duplicate_deep()
		_initialized[file] = false
		soundboard_categories.clear()
		file = dir.get_next()
	
	_initialize_sounds(fallback_name)
	_initialize_sounds(default_chat_sounds_name)
	_initialize_sounds(global_name)
	reloaded.emit()


func get_default_chat_sounds(from: String) -> Array:
	if not _soundboards.has(default_chat_sounds_name):
		print("SoundboardLoader[", OS.get_thread_caller_id(), "]: default chat sounds folder %s does not exist, returning empty..." % [default_chat_sounds_name])
		return []
	
	if not has_default_chat_sound(from):
		print("SoundboardLoader[", OS.get_thread_caller_id(), "]: chat sounds category %s does not exist, returning empty..." % [from])
		return []
	
	if _initialized[default_chat_sounds_name] == false:
		var _is_soundboard_init_finished: bool = await _initialization_finished == default_chat_sounds_name
		
		while not _is_soundboard_init_finished:
			_is_soundboard_init_finished = await _initialization_finished == default_chat_sounds_name
	
	return _soundboards[default_chat_sounds_name][from]


func get_soundboard_sounds(from: String, user_safeguards: bool = true) -> Dictionary[String, Array]:
	if user_safeguards:
		if not has_soundboard(from):
			print("SoundboardLoader[", OS.get_thread_caller_id(), "]: soundboard %s does not exist, returning empty..." % from)
			return {}
	
	if from.matchn("default"):
		from = fallback_name
	
	if not _initialized.has(from):
		return {}
	
	if _initialized[from] == false:
		if not _load_queue.has(from):
			print("SoundboardLoader[", OS.get_thread_caller_id(), "]: soundboard %s accessed for the first time, initializing..." % from)
			_initialize_sounds(from)
		
		var _is_soundboard_init_finished: bool = await _initialization_finished == from
		
		while not _is_soundboard_init_finished:
			_is_soundboard_init_finished = await _initialization_finished == from
	
	if from.matchn("default"):
		return _soundboards[fallback_name]
	
	return _soundboards[from]


func get_rand_new_viewer_chat_sound() -> String:
	return _default_chat_sounds[randi() % _default_chat_sounds.size()]


func has_soundboard(soundboard_name: String) -> bool:
	if soundboard_name.matchn("default"):
		return true
	
	var checks: Array[bool] = [
		not soundboard_name == template_name,
		not soundboard_name == global_name,
		not soundboard_name == fallback_name,
		not soundboard_name == default_chat_sounds_name
	]
	
	return _soundboards.has(soundboard_name) and not true in checks


func has_default_chat_sound(chat_sound_name: String) -> bool:
	return _soundboards[default_chat_sounds_name].has(chat_sound_name)
