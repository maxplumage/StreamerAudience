extends EventHandlerTwitchChannelReward

func _notification(what: int) -> void:
	if what == NOTIFICATION_HANDLE_EVENT:
		var viewer_to_silence: Viewer = get_viewer(input)
		
		if not viewer_to_silence:
			streamer_bot.refund_reward(redemption_data, "user with name ", input, " not found.")
			event_set_status(false)
			return
		
		viewer_to_silence.silence(15)
		streamer_bot.bot_say(input, " was silenced by ", user_name, "!")
		event_set_status(true)
