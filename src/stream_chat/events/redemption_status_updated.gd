extends EventHandler

func _notification(what: int) -> void:
	if what == NOTIFICATION_EVENT_SUCCESS:
		if data_get("data:status", "cancelled") == "fulfilled":
			var notification: ChatText = root.create_chat_notification()
			var user_name: String = data_get("data:user_name", "undefined")
			var user_input: String = data_get("data:user_input", "")
			var reward: String = data_get("data:reward:title", "undefined")
			var profile_pic: Texture2D = await  root.request_profile_picture(data_get("data:user_id", "-1"))
			
			notification.text = str("[img]", user_name, " redeemed ", reward)
			notification.emote_images = [profile_pic]
			
			if not user_input.is_empty():
				notification.text += str(" with input ", user_input, ".")
			else:
				notification.text += "."
			
			root.add_to_queue(notification)
	
	mark_call_as_finished(what)
