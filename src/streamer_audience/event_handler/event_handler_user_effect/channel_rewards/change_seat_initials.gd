extends EventHandlerTwitchChannelReward

func _notification(what: int) -> void:
	if what == NOTIFICATION_PRE_EVENT_CHECKS:
		if not input.length() == 3:
			mark_as_failed("input must be three characters.")
	
	if what == NOTIFICATION_HANDLE_EVENT:
		var row_seat_idx: Array[int] = get_viewer_seat_index(get_viewer(user_name))
		var seat: Seat = get_seat_at_index(row_seat_idx[0], row_seat_idx[1])
		
		ViewerDatabase.viewer_data_set_var(user_id, "seat_initials", input)
		seat.seat_initials_label.text = input
	
	mark_call_as_finished(what)
