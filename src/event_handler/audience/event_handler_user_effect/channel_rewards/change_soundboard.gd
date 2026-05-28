extends EventHandlerTwitchChannelReward

func _notification(what: int) -> void:
	if what == NOTIFICATION_HANDLE_EVENT:
		var soundboard_dict: Dictionary = ViewerDatabase.viewer_data_get_var(user_id, "soundboard")
		
		if not SoundboardLoader.has_soundboard(input):
			streamer_bot.refund_reward(redemption_data, "soundboard ", input, " not found.")
			event_set_status(false)
			return
		
		if input.matchn("default"):
			soundboard_dict.is_default = true
			soundboard_dict.name = SoundboardLoader.get_rand_new_viewer_chat_sound()
		else:
			soundboard_dict.name = input
		
		var viewer: Viewer = get_viewer(get_message_user_name())
		
		ViewerDatabase.viewer_data_set_var(user_id, "soundboard", soundboard_dict)
		viewer.load_soundboard(soundboard_dict)
		event_set_status(true)
