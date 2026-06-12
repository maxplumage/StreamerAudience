extends EventHandlerTwitchChannelReward

var soundboard_dict: Dictionary = {}

func _notification(what: int) -> void:
	if what == NOTIFICATION_SETUP:
		soundboard_dict = ViewerDatabase.viewer_data_get_var(user_id, "soundboard")
	
	if what == NOTIFICATION_PRE_EVENT_CHECKS:
		if not SoundboardLoader.has_soundboard(input):
			mark_as_failed("soundboard ", input, " not found.")
	
	if what == NOTIFICATION_HANDLE_EVENT:
		if input.matchn("default"):
			soundboard_dict.is_default = true
			soundboard_dict.name = SoundboardLoader.get_rand_new_viewer_chat_sound()
		else:
			soundboard_dict.name = input
		
		var viewer: Viewer = get_viewer(user_name)
		
		ViewerDatabase.viewer_data_set_var(user_id, "soundboard", soundboard_dict)
		viewer.load_soundboard(soundboard_dict)
	
	mark_call_as_finished(what)
