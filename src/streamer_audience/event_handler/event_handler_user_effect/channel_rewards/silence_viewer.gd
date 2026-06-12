extends EventHandlerTwitchChannelReward

var viewer_to_silence: Viewer = null

func _notification(what: int) -> void:
	if what == NOTIFICATION_SETUP:
		viewer_to_silence = get_viewer(input)
	
	if what == NOTIFICATION_PRE_EVENT_CHECKS:
		if not viewer_to_silence:
			mark_as_failed("user with name ", input, " not found.")
	
	if what == NOTIFICATION_HANDLE_EVENT:
		viewer_to_silence.silence(15)
		streamer_bot.bot_say(input, " was silenced by ", user_name, "!")
	
	mark_call_as_finished(what)
