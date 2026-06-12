extends EventHandlerAudience

func _notification(what: int) -> void:
	if what == NOTIFICATION_HANDLE_EVENT:
		play_sound_global("Follow")
		
	
	mark_call_as_finished(what)
