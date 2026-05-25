extends EventHandlerUserEffect

func _notification(what: int) -> void:
	if what == NOTIFICATION_SETUP:
		chat_frequency_adjustment = 1.0
	
	if what == NOTIFICATION_HANDLE_EVENT:
		handle_viewer(user_id, user_name)
		var viewer: Viewer = get_viewer(user_name)
		
		if viewer.is_silenced():
			viewer.speak("silenced" if not viewer.is_jailed else "jailed")
			chat_frequency_adjustment = 0.5
			event_set_status(false)
			return
		
		viewer.speak("chat" if not data_get("event:type", "").matchn("FirstWords") else "greetings")
		viewer.is_sleeping = false
		event_set_status(true)
	
	if what == NOTIFICATION_EVENT_FINISHED:
		print(user_name, "[", user_id, "]: ", data_get("data:message:message", ""))
