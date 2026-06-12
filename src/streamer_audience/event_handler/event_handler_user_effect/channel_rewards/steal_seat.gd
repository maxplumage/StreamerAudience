extends EventHandlerTwitchChannelReward

var viewer_to_eject: Viewer = null

func _notification(what: int) -> void:
	if what == NOTIFICATION_SETUP:
		alignment_adjustment = -5.0
		viewer_to_eject = get_viewer(input)
	
	if what == NOTIFICATION_PRE_EVENT_CHECKS:
		if not viewer_to_eject:
			mark_as_failed("viewer with name ", input, " not found.")
			return
		
		if not is_viewer_seated(viewer_to_eject):
			mark_as_failed("viewer ", input, " does not have a seat.")
			return
	
	if what == NOTIFICATION_HANDLE_EVENT:
		var viewer_thief: Viewer = get_viewer(user_name)
		var viewer_chat_frequency: float = ViewerDatabase.viewer_data_get_var(viewer_to_eject.id, "chat_frequency")
		var viewer_sanity: float = ViewerDatabase.viewer_data_get_var(viewer_to_eject.id, "sanity")	
		var chance_to_steal: float = 0.0
		var roll: float = randf_range(0, 100)
		
		chance_to_steal += viewer_chat_frequency * 0.25
		chance_to_steal += (100 - viewer_sanity) * 0.75
		
		if viewer_to_eject.is_sleeping:
			chance_to_steal = 100
		
		if not roll <= chance_to_steal:
			viewer_thief.is_jailed = true
			viewer_thief.silence(900)
			
			if is_viewer_seated(viewer_thief):
				var row_seat_pair: Array[int] = get_viewer_seat_index(viewer_thief)
				eject_viewer(row_seat_pair[0], row_seat_pair[1])
			
			play_sound_global("Jailed")
			streamer_bot.bot_say(user_name, " attempted to steal ", input, "'s seat but failed! ",
					user_name, " has been sent to jail for attempted theft. (chance to steel: ", 
					int(chance_to_steal), "%, rolled ", int(roll), ")")
			
			return
		
		var row_seat_pair: Array[int] = get_viewer_seat_index(viewer_to_eject)
		var row: int = row_seat_pair[0]
		var seat: int = row_seat_pair[1]
		
		if is_viewer_seated(viewer_thief):
			var thief_seat_row_pair: Array[int] = get_viewer_seat_index(viewer_thief)
			var row_thief: int = thief_seat_row_pair[0]
			var seat_thief: int = thief_seat_row_pair[1]
			
			eject_viewer(row_thief, seat_thief)
		
		eject_viewer(row, seat)
		seat_viewer(viewer_thief, row, seat)
		play_sound_global("StealSeat")
		streamer_bot.bot_say(user_name, " has successfully stolen ", input, "'s seat! (chance to steal: ", 
				int(chance_to_steal), "%, rolled ", int(roll), ")")
	
	mark_call_as_finished(what)
