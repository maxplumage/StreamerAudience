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
		match title:
			"Scream":
				chat_frequency_adjustment = 5
				sanity_adjustment = -5
			"Complement":
				alignment_adjustment = 2
			"Insult":
				alignment_adjustment = -2
			"Cheer":
				alignment_adjustment = 1
			"Jeer":
				alignment_adjustment = -1
			"WHAT":
				chat_frequency_adjustment = 3
				sanity_adjustment = -2
			"Words of Wisdom":
				alignment_adjustment = 2
				sanity_adjustment = 2
			"Words of Insanity":
				alignment_adjustment = -2
				sanity_adjustment = -2
		
		viewer.speak(title.to_lower())
	
	mark_call_as_finished(what)
