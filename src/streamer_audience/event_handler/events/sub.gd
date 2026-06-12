extends EventHandlerAudience

func _notification(what: int) -> void:
	if what == NOTIFICATION_HANDLE_EVENT:
		var tier: int = int(data_get("data:sub_tier")) / 1000
		
		if data_get("data:is_prime"):
			tier = 0
		
		match tier:
			0:
				play_sound_global("Tier Prime")
			1:
				play_sound_global("Tier 1")
			2:
				play_sound_global("Tier 2")
			3:
				play_sound_global("Tier 3")
	
	mark_call_as_finished(what)
