extends EventHandlerTwitchChannelReward

func _notification(what: int) -> void:
	if what == NOTIFICATION_HANDLE_EVENT:
		var viewer_target: Viewer = get_viewer(input)
		
		if not viewer_target:
			streamer_bot.refund_reward(redemption_data, "user with name ", input, " not found.")
			event_set_status(false)
			return
		
		var user_name: String = get_message_user_name()
		var viewer_alignment: float = ViewerDatabase.viewer_data_get_var(viewer_target.id, "ailgnment", 0.0)
		var viewer_sanity: float = ViewerDatabase.viewer_data_get_var(viewer_target.id, "sanity", 0.0)
		var viewer_chat_frequency: float = ViewerDatabase.viewer_data_get_var(viewer_target.id, "chat_frequency")
		var chance_to_jail: float = 0.0
		var roll: float = randf_range(0, 100)
		
		chance_to_jail += 50 * ((100 - viewer_sanity) / 100)
		chance_to_jail += max(-50 + viewer_alignment, 0)
		chance_to_jail += viewer_chat_frequency * 0.33
		
		if viewer_target.is_sleeping:
			chance_to_jail = 0
		
		if not roll <= chance_to_jail:
			var failed_reason: String = str(user_name, " attempted to send ", input, " to jail, but failed. ")
			
			if viewer_target.is_sleeping:
				failed_reason += str(user_name, " has been sent to jail for discrimination against the homeless. ")
			else:
				failed_reason += str(user_name, " has been sent to jail for wasting security resources. ")
			
			failed_reason += str("(chance to jail: ", int(chance_to_jail), "%, rolled ", int(roll), ")")
			viewer_target = get_viewer(user_name)
			streamer_bot.bot_say(failed_reason)
		else:
			streamer_bot.bot_say(input, " was sent to jail by ", user_name, "! (Chance to jail: ",
					int(chance_to_jail), "%, rolled ", int(roll), ")")
		
		viewer_target.is_jailed = true
		viewer_target.silence(900)
		
		if is_viewer_seated(viewer_target):
			var seat_index: Array[int] = get_viewer_seat_index(viewer_target)
			eject_viewer(seat_index[0], seat_index[1])
		
		root.play_sound_global("Jailed")
		event_set_status(true)
