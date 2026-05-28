extends Object
class_name EventHandler

const NOTIFICATION_HANDLE_EVENT: int = 10
const NOTIFICATION_EVENT_FINISHED: int = 11
const NOTIFICATION_SETUP: int = 12

var root: Node = null
var streamer_bot: StreamerBot = null

var _message_data: Dictionary = {}
var _propagation_handle_event_status: Array[bool] = []



func _init(data: Dictionary, streamer_bot_instance: StreamerBot) -> void:
	_message_data = data
	streamer_bot = streamer_bot_instance
	_message_data.make_read_only()
	notification(NOTIFICATION_SETUP)


func _notification(what: int) -> void:
	if what == NOTIFICATION_EVENT_FINISHED:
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


func event_set_status(is_success: bool) -> void:
	_propagation_handle_event_status.append(is_success)


func handle_event() -> void:
	notification(NOTIFICATION_HANDLE_EVENT)
	notification(NOTIFICATION_EVENT_FINISHED, true)



func is_success() -> bool:
	return not false in _propagation_handle_event_status
