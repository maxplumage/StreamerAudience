extends EventHandlerTwitchChannelReward

func _notification(what: int) -> void:
	if what == NOTIFICATION_HANDLE_EVENT:
		var seat_row_pair: PackedStringArray = input.split(",")
		var row: int = int(seat_row_pair[0]) - 1
		var seat: int = int(seat_row_pair[1]) - 1
		
		if not is_seat_available(row, seat):
			streamer_bot.refund_reward(redemption_data, "seat ", seat + 1, " in row ", row + 1, 
					" is either occupied or does not exist.")
			event_set_status(false)
			return
		
		var viewer: Viewer = get_viewer(user_name)
		var previous_seat: Array[int] = get_viewer_seat_index(viewer)
		
		if not previous_seat.is_empty():
			eject_viewer(previous_seat[0], previous_seat[1])
		
		seat_viewer(viewer, row, seat)
		event_set_status(true)
