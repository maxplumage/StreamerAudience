extends AudioEmitter
class_name Soundboard

var panning: float = 0.0:
	set = set_panning

var _audio_bus_idx: int = -1
var _is_audio_bus_update_queued: bool = false
var _is_getting_sounds_from_soundboard: bool = false



func _ready() -> void:
	_audio_bus_idx = AudioServer.bus_count
	AudioServer.add_bus(_audio_bus_idx)
	AudioServer.set_bus_send(_audio_bus_idx, "ViewerMaster")
	
	var template_idx: int = AudioServer.get_bus_index("ViewerAudioTemplate")
	
	for i in AudioServer.get_bus_effect_count(template_idx):
		AudioServer.add_bus_effect(_audio_bus_idx, AudioServer.get_bus_effect(template_idx, i))
		AudioServer.set_bus_volume_db(_audio_bus_idx, AudioServer.get_bus_volume_db(template_idx))
	
	AudioServer.add_bus_effect(_audio_bus_idx, AudioEffectPanner.new())
	update_audio_bus()



func update_audio_bus() -> void:
	if not is_node_ready():
		await ready
	
	if _is_audio_bus_update_queued:
		return
	
	_is_audio_bus_update_queued = true
	await get_tree().process_frame
	
	var audio_bus_name: String = ""
	
	if not get_parent().id == -1:
		var viewer_name: String = ViewerDatabase.viewer_data_get_var(get_parent().id, "user_name", "undefined")
		audio_bus_name = str(viewer_name, "[", get_parent().id, "]")
		AudioServer.set_bus_name(_audio_bus_idx, audio_bus_name)
	else:
		audio_bus_name = "ViewerUnused"
	
	set_panning(panning)
	audio_bus = audio_bus_name
	_is_audio_bus_update_queued = false


func load_soundboard(soundboard_dict: Dictionary) -> void:
	var soundboard_sounds: Dictionary[String, Array] = {}
	_is_getting_sounds_from_soundboard = true
	
	if soundboard_dict.is_default:
		soundboard_sounds = await SoundboardLoader.get_soundboard_sounds("default")
		soundboard_sounds.chat = await SoundboardLoader.get_default_chat_sounds(soundboard_dict.name)
		
		if soundboard_sounds.chat.is_empty():
			var rand_chat_sound: String = SoundboardLoader.get_rand_new_viewer_chat_sound()
			soundboard_sounds.chat = await SoundboardLoader.get_default_chat_sounds(rand_chat_sound)
	else:
		soundboard_sounds = await SoundboardLoader.get_soundboard_sounds(soundboard_dict.name)
	
	if soundboard_sounds.is_empty():
		return
	
	sound_bank = SoundBank.new()
	
	for category in soundboard_sounds:
		sound_bank.add_category(category)
		
		for sound in soundboard_sounds[category]:
			sound_bank.add_sound_to_category(category, sound)
	
	_is_getting_sounds_from_soundboard = false



func set_panning(pan: float) -> void:
	panning = pan
	
	var pan_effect: AudioEffectPanner = AudioServer.get_bus_effect(_audio_bus_idx, AudioServer.get_bus_effect_count(_audio_bus_idx) - 1)
	pan_effect.pan = panning



func get_linear_speaking_vol() -> float:
	var vol_left: float = AudioServer.get_bus_peak_volume_left_db(_audio_bus_idx, 0)
	var vol_right: float = AudioServer.get_bus_peak_volume_right_db(_audio_bus_idx, 0)
	
	if vol_left > vol_right:
		return db_to_linear(vol_left)
	
	return db_to_linear(vol_right)


func is_busy() -> bool:
	return _is_audio_bus_update_queued == true or _is_getting_sounds_from_soundboard == true
