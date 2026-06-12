extends EventHandlerTwitchChannelReward

var soundboard_dict: Dictionary = {}



func _notification(what: int) -> void:
	if what == NOTIFICATION_SETUP:
		soundboard_dict = ViewerDatabase.viewer_data_get_var(user_id, "soundboard")
	
	if what == NOTIFICATION_PRE_EVENT_CHECKS:
		if not soundboard_dict.is_default:
			mark_as_failed("you cannot use a custom chat sound with a custom soundboard.")
			return
		
		if not SoundboardLoader.has_default_chat_sound(input):
			mark_as_failed("chat sound ", input, " not found.")
			return
	
	if what == NOTIFICATION_HANDLE_EVENT:
		var viewer: Viewer = get_viewer(user_name)
		
		soundboard_dict.name = input
		ViewerDatabase.viewer_data_set_var(user_id, "soundboard", soundboard_dict)
		viewer.soundboard.load_soundboard(soundboard_dict)
	
	mark_call_as_finished(what)
