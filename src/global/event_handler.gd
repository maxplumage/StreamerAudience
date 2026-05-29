extends Object
class_name EventHandler

const NOTIFICATION_SETUP: int = 10
const NOTIFICATION_PRE_EVENT_CHECKS: int = 11
const NOTIFICATION_HANDLE_EVENT: int = 12
const NOTIFICATION_EVENT_SUCCESS: int = 13
const NOTIFICATION_EVENT_FAILED: int = 14

var root: Node = null
var streamer_bot: StreamerBot = null

var _message_data: Dictionary = {}
var _is_success: bool = true
var _failed_reason: String = ""



func _init(data: Dictionary, streamer_bot_instance: StreamerBot) -> void:
	_message_data = data
	streamer_bot = streamer_bot_instance
	_message_data.make_read_only()


func _notification(what: int) -> void:
	if what == NOTIFICATION_EVENT_SUCCESS or what == NOTIFICATION_EVENT_FAILED:
		call_deferred("free")



func data_get(index: String, default: Variant = null) -> Variant:
	var keys_to_search: PackedStringArray = index.split(":")
	var current_dict: Dictionary = _message_data
	var idx: int = 0
	
	while idx < keys_to_search.size():
		var key: Variant = keys_to_search[idx]
		
		if not current_dict.has(key):
			return default
		
		if idx == keys_to_search.size() - 1:
			return current_dict[key]
		
		current_dict = current_dict[key]
		idx += 1
	
	return default


func mark_as_failed(...reason) -> void:
	if not _is_success:
		return
	
	var failed_message: String = str(reason)
	
	_is_success = false
	failed_message = failed_message.remove_chars('[]",')
	_failed_reason = failed_message


func handle_event() -> void:
	notification(NOTIFICATION_SETUP)
	notification(NOTIFICATION_PRE_EVENT_CHECKS)
	
	if _is_success:
		notification(NOTIFICATION_HANDLE_EVENT)
		notification(NOTIFICATION_EVENT_SUCCESS, true)
	else:
		notification(NOTIFICATION_EVENT_FAILED, true)



func get_failed_reason() -> String:
	return _failed_reason
