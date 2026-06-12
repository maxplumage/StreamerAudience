extends EventHandlerAudience

func _notification(what: int) -> void:
	if what == NOTIFICATION_HANDLE_EVENT:
		var donation: String = data_get("data:args:amount")
		var change: PackedStringArray = donation.split(".")
		
		if change.size() == 2:
			if change[1].length() == 1:
				donation += "0"
		
		streamer_bot.bot_say(data_get("data:args:from", "undef"), " has donated ",
				donation, " ", data_get("data:args:currency", "smackaroons"), 
				"! Thanks!")
		play_sound_donation(float(donation))
	
	mark_call_as_finished(what)
