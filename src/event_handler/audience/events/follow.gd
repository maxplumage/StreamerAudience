extends EventHandlerAudience

func _notification(what: int) -> void:
	if what == NOTIFICATION_HANDLE_EVENT:
		play_sound_global("Follow")
		event_set_status(true)
