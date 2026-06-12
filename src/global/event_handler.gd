extends Object
class_name EventHandler

signal setup_finished
signal pre_event_checks_finished
signal handle_event_finished
signal event_finished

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
var _notifications_max: int = 0
var _notification_calls: Dictionary = {
	NOTIFICATION_SETUP : 0,
	NOTIFICATION_PRE_EVENT_CHECKS : 0,
	NOTIFICATION_HANDLE_EVENT : 0,
	NOTIFICATION_EVENT_SUCCESS : 0,
	NOTIFICATION_EVENT_FAILED : 0,
}



func _init(data: Dictionary, streamer_bot_instance: StreamerBot) -> void:
	_message_data = data
	streamer_bot = streamer_bot_instance
	_message_data.make_read_only()
	
	for i in get_method_list():
		if i.name == "_notification":
			_notifications_max += 1
	
	_notifications_max = max(0, _notifications_max - 1)


func _all_calls_complete(what: int) -> bool:
	return _notification_calls[what] == _notifications_max



func data_get(index: String, default: Variant = null) -> Variant:
	return JILibrary.get_nested_value_from_dictionary(_message_data, index, default)


func mark_as_failed(...reason) -> void:
	if not _is_success:
		return
	
	var failed_message: String = str(reason)
	
	_is_success = false
	failed_message = failed_message.remove_chars('[]",')
	_failed_reason = failed_message


func mark_call_as_finished(what: int) -> void:
	if not _notification_calls.has(what):
		return
	
	_notification_calls[what] += 1
	
	if what == NOTIFICATION_SETUP:
		if _all_calls_complete(NOTIFICATION_SETUP):
			setup_finished.emit()
	
	if what == NOTIFICATION_PRE_EVENT_CHECKS:
		if _all_calls_complete(NOTIFICATION_PRE_EVENT_CHECKS):
			pre_event_checks_finished.emit()
	
	if what == NOTIFICATION_HANDLE_EVENT:
		if _all_calls_complete(NOTIFICATION_HANDLE_EVENT):
			handle_event_finished.emit()
	
	if what == NOTIFICATION_EVENT_SUCCESS:
		if _all_calls_complete(NOTIFICATION_EVENT_SUCCESS):
			event_finished.emit()
	
	if what == NOTIFICATION_EVENT_FAILED:
		if _all_calls_complete(NOTIFICATION_EVENT_FAILED):
			event_finished.emit()


func handle_event() -> void:
	notification(NOTIFICATION_SETUP)
	
	if not _all_calls_complete(NOTIFICATION_SETUP):
		await setup_finished
	
	notification(NOTIFICATION_PRE_EVENT_CHECKS)
	
	if not _all_calls_complete(NOTIFICATION_PRE_EVENT_CHECKS):
		await pre_event_checks_finished
	
	if _is_success:
		notification(NOTIFICATION_HANDLE_EVENT)
		
		if not _all_calls_complete(NOTIFICATION_HANDLE_EVENT):
			await handle_event_finished
		
		notification(NOTIFICATION_EVENT_SUCCESS, true)
		
		if not _all_calls_complete(NOTIFICATION_EVENT_SUCCESS):
			await event_finished
	else:
		notification(NOTIFICATION_EVENT_FAILED, true)
		
		if not _all_calls_complete(NOTIFICATION_EVENT_FAILED):
			await event_finished
	
	call_deferred("free")




func get_failed_reason() -> String:
	return _failed_reason
