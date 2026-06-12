extends EventHandlerTwitchChannelReward

var viewer_to_free: Viewer = null

func _notification(what: int) -> void:
	if what == NOTIFICATION_SETUP:
		viewer_to_free = get_viewer(input)
	
	if what == NOTIFICATION_PRE_EVENT_CHECKS:
		if streamer_bot.is_prediction_in_progress:
			mark_as_failed("please wait until the current prediction is finished.")
			return
		
		if not viewer_to_free:
			mark_as_failed("user with name ", input, " not found.")
			return
		
		if not viewer_to_free.is_jailed:
			mark_as_failed("user ", input, " is not in jail.")
			return
	
	if what == NOTIFICATION_HANDLE_EVENT:
		var args: Dictionary = {JailedViewerName = input}
		
		streamer_bot.do_action("31cf4627-fc02-4f6f-b496-f49607d962ef", args)
		streamer_bot.bot_say("FUND WAR STARTED! Use your channel points to fund an outcome of your choice. The outcome with the most channel points wins!")
	
	mark_call_as_finished(what)
