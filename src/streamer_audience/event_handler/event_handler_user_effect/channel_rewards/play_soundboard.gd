extends EventHandlerTwitchChannelReward

var viewer: Viewer = null



func _notification(what: int) -> void:
	if what == NOTIFICATION_SETUP:
		chat_frequency_adjustment = 2.0
		viewer = get_viewer(user_name)
	
	if what == NOTIFICATION_PRE_EVENT_CHECKS:
		if viewer.is_silenced():
			mark_as_failed("you are silenced for ", int(viewer.get_silenced_time_left()), " seconds!")
	
	if what == NOTIFICATION_HANDLE_EVENT:
		var adj: Dictionary = Config.twitch_event_soundboard_freq.get(title, {})
		
		if not adj.is_empty():
			chat_frequency_adjustment = adj.get("chat_frequency_adjustment", 0.0)
			sanity_adjustment = adj.get("sanity_adjustment", 0.0)
			alignment_adjustment = adj.get("alignment_adjustment", 0.0)
			viewer.speak(title.to_lower())
	
	mark_call_as_finished(what)
