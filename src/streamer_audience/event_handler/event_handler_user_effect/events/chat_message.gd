extends EventHandlerUserEffect

func _notification(what: int) -> void:
	if what == NOTIFICATION_SETUP:
		chat_frequency_adjustment = Config.twitch_event_chat_message_freq
	
	if what == NOTIFICATION_PRE_EVENT_CHECKS:
		if user_id in streamer_bot.bot_list:
			mark_as_failed("bot message, ignoring...")
	
	if what == NOTIFICATION_HANDLE_EVENT:
		handle_viewer(user_id, user_name)
		var viewer: Viewer = get_viewer(user_name)
		
		if viewer.is_silenced():
			viewer.speak("silenced" if not viewer.is_jailed else "jailed")
			chat_frequency_adjustment = Config.twitch_event_chat_message_freq * 0.5
			
			return
		
		viewer.speak("chat" if not data_get("event:type", "").matchn("FirstWords") else "greetings")
		viewer.is_sleeping = false
		
	
	if what == NOTIFICATION_EVENT_SUCCESS:
		print(user_name, "[", user_id, "]: ", data_get("data:message:message", ""))
	
	mark_call_as_finished(what)
