@tool
extends RefCounted
class_name SoundBankCategory

var sounds: Array[AudioStream] = []
var _last_stream: AudioStream = null
var _last_stream_idx: int = 0



func has_sound(sound: AudioStream) -> bool:
	return sound in sounds


func get_next_stream() -> AudioStream:
	if sounds.is_empty():
		return null
	
	_last_stream_idx = wrapi(_last_stream_idx + 1, 0, sounds.size())
	return sounds[_last_stream_idx]


func get_rand_stream() -> AudioStream:
	if sounds.is_empty():
		return null
	
	var rand_idx: int = randi() % sounds.size()
	var chosen_stream: AudioStream = sounds[rand_idx]
	
	_last_stream = chosen_stream
	_last_stream_idx = rand_idx
	return chosen_stream


func get_last_stream() -> AudioStream:
	return _last_stream
