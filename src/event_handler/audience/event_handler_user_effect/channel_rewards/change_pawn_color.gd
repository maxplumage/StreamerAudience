extends EventHandlerTwitchChannelReward

func _notification(what: int) -> void:
	if what == NOTIFICATION_HANDLE_EVENT:
		if not Color.html_is_valid(input):
			streamer_bot.refund_reward(redemption_data, "not a valid HTML color code.")
			event_set_status(false)
			return

		var html_color: Color = Color(input, 1.0)
		var row_seat_idx: Array[int] = get_viewer_seat_index(get_viewer(user_name))
		var pawn: Pawn = get_pawn_at_seat(row_seat_idx[0], row_seat_idx[1])
		
		pawn.set_color(html_color)
		ViewerDatabase.viewer_data_set_var(get_message_user_id(), "pawn_color", input)
		event_set_status(true)
