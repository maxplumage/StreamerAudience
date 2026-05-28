extends EventHandlerTwitchChannelReward

func _notification(what: int) -> void:
	if what == NOTIFICATION_HANDLE_EVENT:
		var user_id: int = get_message_user_id()
		var soundboard_dict: Dictionary = ViewerDatabase.viewer_data_get_var(user_id, "soundboard")
		
		if not soundboard_dict.is_default:
			streamer_bot.refund_reward(redemption_data, "you cannot use a custom chat sound with a custom soundboard.")
			event_set_status(false)
			return
		
		if not SoundboardLoader.has_default_chat_sound(input):
			streamer_bot.refund_reward(redemption_data, "chat sound ", input, " not found.")
			event_set_status(false)
			return
		
		var viewer: Viewer = get_viewer(get_message_user_name())
		
		soundboard_dict.name = input
		ViewerDatabase.viewer_data_set_var(user_id, "soundboard", soundboard_dict)
		viewer.soundboard.load_soundboard(soundboard_dict)
		event_set_status(false)
