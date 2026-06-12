extends EventHandler

var parts: Array = []

func _notification(what: int) -> void:
	if what == NOTIFICATION_PRE_EVENT_CHECKS:
		parts = data_get("data:parts", [])
		
		if parts.is_empty():
			mark_as_failed("chat message is empty.")
	
	if what == NOTIFICATION_HANDLE_EVENT:
		var text: String = ""
		var emotes: Array[Texture2D] = []
		var profile_picture: Texture2D = await root.request_profile_picture(data_get("data:user:id"))
		var last_type: String = ""
		
		for i in parts:
			match i.type:
				"text":
					if not i.text.is_empty() and not i.text == " ":
						var new_text: String = i.text
						
						if last_type == "emote":
							if new_text.begins_with(" "):
								new_text = new_text.erase(0)
						
						text += new_text
				"emote":
					var requested_emote: Texture2D = await root.request_emote(i.imageUrl)
					
					if last_type == "text":
						if text.ends_with(" "):
							text = text.erase(text.length() - 1)
					
					text += str("[img]")
					emotes.append(requested_emote)
			
			last_type = i.type
		
		var new_message: Control = root.create_chat_message()
		new_message.initialize_message(int(data_get("data:user:id")), text, profile_picture, emotes)
		root.add_to_queue(new_message)
	
	mark_call_as_finished(what)


func get_emote_cache() -> HTTPRequest:
	return root.emote_cache
