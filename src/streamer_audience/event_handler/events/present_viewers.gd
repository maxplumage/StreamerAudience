extends EventHandlerAudience

var users: Dictionary = {}



func _notification(what: int) -> void:
	if what == NOTIFICATION_SETUP:
		var present_viewers: Dictionary = data_get("data:args", {})
		
		for i in present_viewers:
			users[int(i)] = present_viewers[i]
	
	if what == NOTIFICATION_HANDLE_EVENT:
		for i in users:
			if not i in streamer_bot.bot_list:
				handle_viewer(i, users[i])
		
		for i in get_viewer_nodes():
			var node_id: int = int(i.name.split("[")[1])
			
			if not node_id in users.keys():
				if i.is_silenced():
					if is_viewer_seated(i):
						var row_seat_arr: Array[int] = get_viewer_seat_index(i)
						var row: int = row_seat_arr[0]
						var seat: int = row_seat_arr[1]
						
						eject_viewer(row, seat)
				else:
					i.queue_free()
	
	mark_call_as_finished(what)
