extends EventHandlerAudience
class_name EventHandlerUserEffect

var alignment_adjustment: float = 0.0
var sanity_adjustment: float = 0.0
var chat_frequency_adjustment: float = 0.0



func _notification(what: int) -> void:
	if what == NOTIFICATION_EVENT_SUCCESS:
		var user_id: int = get_message_user_id()
		
		ViewerDatabase.viewer_data_increment_var(user_id, "alignment", alignment_adjustment, 0, 100)
		ViewerDatabase.viewer_data_increment_var(user_id, "sanity", sanity_adjustment, 0, 100)
		ViewerDatabase.viewer_data_increment_var(user_id, "chat_frequency", chat_frequency_adjustment, 0, 100)
	
	mark_call_as_finished(what)
