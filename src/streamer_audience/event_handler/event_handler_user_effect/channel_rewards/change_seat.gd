extends EventHandlerTwitchChannelReward

var seat_row_pair: PackedStringArray = []
var row: int = -1
var seat: int = -1

func _notification(what: int) -> void:
	if what == NOTIFICATION_SETUP:
		seat_row_pair = input.split(",")
		row = int(seat_row_pair[0]) - 1
		seat = int(seat_row_pair[1]) - 1
	
	if what == NOTIFICATION_PRE_EVENT_CHECKS:
		if not is_seat_available(row, seat):
			mark_as_failed("seat ", seat + 1, " in row ", row + 1, 
					" is either occupied or does not exist.")
	
	if what == NOTIFICATION_HANDLE_EVENT:
		var viewer: Viewer = get_viewer(user_name)
		var previous_seat: Array[int] = get_viewer_seat_index(viewer)
		
		if not previous_seat.is_empty():
			eject_viewer(previous_seat[0], previous_seat[1])
		
		seat_viewer(viewer, row, seat)
	
	mark_call_as_finished(what)
