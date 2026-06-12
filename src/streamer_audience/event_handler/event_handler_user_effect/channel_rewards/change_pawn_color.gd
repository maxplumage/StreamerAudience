extends EventHandlerTwitchChannelReward

func _notification(what: int) -> void:
	if what == NOTIFICATION_PRE_EVENT_CHECKS:
		if not Color.html_is_valid(input):
			mark_as_failed("not a valid HTML color code.")
	
	if what == NOTIFICATION_HANDLE_EVENT:
		var html_color: Color = Color(input, 1.0)
		var row_seat_idx: Array[int] = get_viewer_seat_index(get_viewer(user_name))
		var pawn: Pawn = get_pawn_at_seat(row_seat_idx[0], row_seat_idx[1])
		
		pawn.set_color(html_color)
		ViewerDatabase.viewer_data_set_var(get_message_user_id(), "pawn_color", input)
	
	mark_call_as_finished(what)
