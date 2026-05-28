extends AudioEmitter

var _donation: Dictionary[String, Dictionary] = {
	"range" : {},
	"static" : {}
}
var _is_getting_sounds_from_soundboard: bool = false



func _ready() -> void:
	_is_getting_sounds_from_soundboard = true
	var soundboard_sounds: Dictionary[String, Array] = await SoundboardLoader.get_soundboard_sounds("00 - Global", false)
	
	if soundboard_sounds.is_empty():
		return
	
	sound_bank = SoundBank.new()
	
	for category in soundboard_sounds:
		var split: PackedStringArray = category.split(": ")
		
		match split[0]:
			_ when split[0].begins_with("DonoRange"):
				var range_splits: PackedStringArray = split[1].split(", ")
				var range_priority: int = split[0].to_int()
				var range_array: Array[Array] = []
				
				for i in range_splits:
					range_array.append(i.split_floats(" - "))
				
				if range_array.size() == 1:
					var potential_inf_arr: Array = range_array[0]
					
					if potential_inf_arr.size() == 1:
						if range_splits[0].ends_with("+"):
							potential_inf_arr.append(INF)
				
				if not _donation["range"].has(range_priority):
					_donation["range"][range_priority] = {}
				
				# An array in a dict in a dict in a dict. Pinacle of data management.
				_donation["range"][range_priority][range_array] = category
			"DonoStatic":
				_donation["static"][split[1].split_floats(", ")] = category
		
		sound_bank.add_category(category)
		
		for sound in soundboard_sounds[category]:
			sound_bank.add_sound_to_category(category, sound)
	
	_is_getting_sounds_from_soundboard = false



func play_sound_donation(donation_amount: float) -> void:
	for static_arr: PackedFloat64Array in _donation.static:
		for value: float in static_arr:
			if is_equal_approx(value, donation_amount):
				play_sound(PlayerType.NORMAL, _donation.static[static_arr])
				return
	
	for priority: int in _donation["range"]:
		for range_arr: Array in _donation["range"][priority]: 
			for range: Array in range_arr:
				if donation_amount >= range[0] and donation_amount <= range[1]:
					play_sound(PlayerType.NORMAL, _donation["range"][priority][range_arr])
					return
	



func get_linear_speaking_vol() -> float:
	var audio_bus_idx: int = AudioServer.get_bus_index(audio_bus)
	var vol_left: float = AudioServer.get_bus_peak_volume_left_db(audio_bus_idx, 0)
	var vol_right: float = AudioServer.get_bus_peak_volume_right_db(audio_bus_idx, 0)
	
	if vol_left > vol_right:
		return db_to_linear(vol_left)
	
	return db_to_linear(vol_right)


func is_busy() -> bool:
	return _is_getting_sounds_from_soundboard == true
