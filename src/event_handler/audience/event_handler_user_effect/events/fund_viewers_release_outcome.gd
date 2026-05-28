extends EventHandlerAudience

enum Outcome {YES, NO, UNDETERMINED = -1}
enum WinReason {POINTS, USERS, UNDETERMINED = -1}

func _notification(what: int) -> void:
	if what == NOTIFICATION_HANDLE_EVENT:
		var title: String = data_get("data:title")
		
		if not title.begins_with("Should ") and title.ends_with(" be freed from jail?"):
			event_set_status(false)
			return
		
		var jailed_viewer: Viewer = get_viewer(
					title.lstrip("Should ").rstrip(" be freed from jail?")
		)
		
		var outcomes: Array = data_get("data:outcomes")
		var winner: Outcome = Outcome.UNDETERMINED
		var reason: WinReason = WinReason.UNDETERMINED
		outcomes[0].channel_points = 100
		outcomes[1].channel_points = 100
		outcomes[0].users = 10
		outcomes[1].users = 5
		
		if outcomes[0].channel_points > outcomes[1].channel_points:
			winner = Outcome.YES
			reason = WinReason.POINTS
		elif outcomes[0].channel_points < outcomes[1].channel_points:
			winner = Outcome.NO
			reason = WinReason.POINTS
		elif outcomes[0].users > outcomes[1].users:
			winner = Outcome.YES
			reason = WinReason.USERS
		elif outcomes[0].users < outcomes[1].users:
			winner = Outcome.NO
			reason = WinReason.USERS
		
		if winner == Outcome.YES and reason == WinReason.POINTS:
			streamer_bot.bot_say("Fund successful! ", jailed_viewer.get_user_name(), " has been released from custody!")
		elif winner == Outcome.NO and reason == WinReason.POINTS:
			streamer_bot.bot_say("Fund failed. ", jailed_viewer.get_user_name(), " shall remain in custody.")
		elif winner == Outcome.YES and reason == WinReason.USERS:
			streamer_bot.bot_say("Funds were tied, but more viewers demanded freedom! ",
					jailed_viewer.get_user_name(), " has been released from custody!")
		elif winner == Outcome.NO and reason == WinReason.USERS: 
			streamer_bot.bot_say("Fund were tied, but more viewers demanded justice. ", 
					jailed_viewer.get_user_name(), " shall remain in custody.")
		
		if winner == Outcome.YES:
			jailed_viewer.unsilence()
		
		streamer_bot.do_action("0c6c8882-0fdd-45fc-b1b6-a658cc3fed46", {WinningOutcome = winner})
		event_set_status(true)
