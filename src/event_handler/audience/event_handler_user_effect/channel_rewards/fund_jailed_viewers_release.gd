extends EventHandlerTwitchChannelReward

func _notification(what: int) -> void:
	if what == NOTIFICATION_HANDLE_EVENT:
		var viewer_to_free: Viewer = get_viewer(input)
		
		if not viewer_to_free:
			streamer_bot.refund_reward(redemption_data, "user with name ", input, " not found.")
			event_set_status(false)
			return
		
		if not viewer_to_free.is_jailed:
			streamer_bot.refund_reward(redemption_data, "user ", input, " is not in jail.")
			event_set_status(false)
			return
		
		var args: Dictionary = {
			JailedViewerName = input
		}
		
		streamer_bot.do_action("31cf4627-fc02-4f6f-b496-f49607d962ef", args)
		streamer_bot.bot_say("FUND WAR STARTED! Use your channel points to fund an outcome of your choice. The outcome with the most channel points wins!")
