extends Logger
class_name OutputReader

signal message_received(message: String, is_error: bool)



func _log_message(message: String, error: bool) -> void:
	message_received.emit(message, error)
