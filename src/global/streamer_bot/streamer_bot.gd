extends Node
class_name StreamerBot

signal event_received(event: EventHandler)

static var streamer_bot_id_global: String = "StreamerSuite"
static var websocket_url: String = "ws://127.0.0.1:8080/"
static var is_prediction_in_progress: bool = false
static var bot_list: PackedInt32Array = [431199284, 402337290]

static var _streamer_bot_instances: Array[StreamerBot] = []
static var _global_client: WebSocketClient = WebSocketClient.new()
static var _global_manager: StreamerBot = null
static var _global_events: Dictionary[String, Array] = {}
static var _is_global_initialized: bool = false
static var _global_attempting_reconnect: bool = false

var streamer_bot_id: String = "undefined"

var _subscribed_events: Dictionary[String, Dictionary] = {}
var _client: WebSocketClient = WebSocketClient.new()
var _attempting_reconnect: bool = false



static func _static_init() -> void: 
	_global_events.twitch = ["PredictionCreated", "PredictionCompleted"]



func _init() -> void:
	_streamer_bot_instances.append(self)
	_client.connected_to_server.connect(_on_local_client_connected_to_server)
	_client.connection_closed.connect(_on_local_client_connection_closed)
	_client.message_received.connect(_on_local_client_message_received)



func _ready():
	if not _is_global_initialized:
		_set_global_manager(self)
		_is_global_initialized = true
	
	print("StreamerBot: Looking for Streamerbot server...")
	var error = _client.connect_to_url(websocket_url)
	
	if error != OK:
		print("StreamerBot: Error connecting to ", websocket_url, ", retrying connection...")
		attempt_reconnect()


func _exit_tree() -> void:
	_streamer_bot_instances.erase(self)
	
	if _global_manager == self:
		_global_manager = _streamer_bot_instances.front()


func  _process(delta: float) -> void:
	_client.poll()
	
	if _global_manager == self:
		_global_client.poll()



func _is_bot(id: int) -> bool:
	return id in bot_list


func _is_ready_to_subscribe(global: bool = false) -> bool:
	var client: WebSocketClient = _client if not global else _global_client
	
	var connection_checks: Array[bool] = [
		client.last_state == WebSocketPeer.STATE_CLOSED,
		client.last_state == WebSocketPeer.STATE_CONNECTING
	]
	
	return not true in connection_checks


func _set_global_manager(streamer_bot_instance: StreamerBot) -> void:
	if _global_manager:
		_global_client.connected_to_server.disconnect(_global_manager._on_global_client_connected_to_server)
		_global_client.connection_closed.disconnect(_global_manager._on_global_client_connection_closed)
		_global_client.message_received.disconnect(streamer_bot_instance._on_global_client_message_received)
	
	_global_manager = streamer_bot_instance
	
	if streamer_bot_instance:
		_global_client.connected_to_server.connect(_global_manager._on_global_client_connected_to_server)
		_global_client.connection_closed.connect(_global_manager._on_global_client_connection_closed)
		_global_client.message_received.connect(_global_manager._on_global_client_message_received)
		
		if _global_client.last_state == WebSocketPeer.STATE_CLOSED:
			attempt_reconnect(true)
	else:
		_global_client.close()
		_is_global_initialized = false


func _get_streamer_bot_name_global() -> String:
	return str(streamer_bot_id_global, ":global")


func _get_user_name_from_data(parsed_data: Dictionary) -> String:
	if not parsed_data.has("data"):
		return ""
	
	if parsed_data["data"].has("user"):
		return parsed_data["data"]["user"].name
	
	if parsed_data["data"].has("user_name"):
		return parsed_data["data"].user_name
	
	return ""


func _get_user_id_from_data(parsed_data: Dictionary) -> int:
	if not parsed_data.has("data"):
		return -1
	
	if parsed_data["data"].has("user"):
		return int(parsed_data["data"]["user"].id)
	
	if parsed_data["data"].has("user_id"):
		return int(parsed_data["data"]["user_id"])
	
	return -1



func refund_reward(redemption_data: Dictionary, ...rejection_reason) -> void:
	redemption_data.reason = rejection_reason
	do_action("e2815619-24a3-4814-9645-fbfbf0ea12b2", redemption_data)
	print("StreamerBot: refunded ", redemption_data.reward, " from ", 
			redemption_data.userName, "[", redemption_data.userId,"] with input",
					redemption_data.rawInput, ". Reason: ", rejection_reason
	)
	bot_say("Sorry ", redemption_data.userName, ", your reward redemption 
			was rejected for the following: ", "".join(rejection_reason)
	)


func bot_say(...message) -> void:
	do_action("70108069-3e56-4af9-9f51-08953d45b5c0", {message = "".join(message)})


func do_action(action_id: String, args: Dictionary = {}) -> void:
	var dict: Dictionary = {
		request = "DoAction",
		action = {
			id = action_id,
		},
		args = args,
		id = get_streamer_bot_name()
	}
	_client.send(JSON.stringify(dict))


func add_sub_event(source: String, event: String, event_handler_script: GDScript,
			sub_events: PackedStringArray) -> void:
	if not _subscribed_events.has(source):
		return
	
	if not _subscribed_events[source].has(event):
		return
	
	_subscribed_events[source][event].sub_events[sub_events] = event_handler_script


func subscribe_to_event(source: String, event: String, event_handler_script: GDScript, sub_events_data_index: String = "") -> void:
	if not _subscribed_events.has(source):
		_subscribed_events[source] = {}
	
	var is_subscribed: bool = _subscribed_events[source].has(event)
	
	if source.matchn("General"):
		is_subscribed = not _subscribed_events[source].is_empty()
	
	_subscribed_events[source][event] = {
		"event_handler_script": event_handler_script,
		"sub_events": {},
		"sub_events_data_index": sub_events_data_index
	}
	
	if _is_ready_to_subscribe():
		var subscribe_request: Dictionary = {
			"request": "Subscribe",
			"id": get_streamer_bot_name(),
			"events": {source : [event]}
		}
		
		if source.matchn("General"):
			subscribe_request.events = {source: ["Custom"]}
		
		_client.send(JSON.stringify(subscribe_request))


func attempt_reconnect(global: bool = false) -> void:
	if global:
		if _global_attempting_reconnect:
			return
	elif _attempting_reconnect:
		return
	
	var client: WebSocketClient = _client if not global else _global_client
	
	if client.last_state == WebSocketPeer.STATE_OPEN:
		return
	
	if global:
		_global_attempting_reconnect = true
	else:
		_attempting_reconnect = true
	
	while client.last_state == WebSocketPeer.STATE_CLOSED:
		client.connect_to_url(websocket_url)
		await get_tree().create_timer(1.0).timeout
	
	if global:
		_global_attempting_reconnect = false
	else:
		_attempting_reconnect = false


func get_streamer_bot_name() -> String:
	return str(streamer_bot_id_global, ":", streamer_bot_id) 



func _on_local_client_connection_closed():
	var ws = _client.get_socket()
	print(get_streamer_bot_name(), ": disconnected with code ",ws.get_close_code(), " reason ", ws.get_close_reason(), 
			". Retrying connection...")
	
	attempt_reconnect()


func _on_local_client_connected_to_server() -> void:
	for source in _subscribed_events:
		var subscribe_request: Dictionary = {
			"request": "Subscribe",
			"id": get_streamer_bot_name(),
			"events": {source : _subscribed_events[source].keys()}
		}
		
		if source.matchn("General"):
			subscribe_request.events = {source: ["Custom"]}
		
		var connection_checks: Array[bool] = [
			_client.last_state == WebSocketPeer.STATE_CLOSED,
			_client.last_state == WebSocketPeer.STATE_CONNECTING
		]
		
		if true in connection_checks:
			await _client.connected_to_server
		
		_client.send(JSON.stringify(subscribe_request))
	
	print(get_streamer_bot_name(), ": successfully connect to StreamerBot.")




func _on_local_client_message_received(message: String) -> void:
	var parsed = JSON.parse_string(message)
	print(message)
	
	if not parsed.has("data"):
		return
	
	if _is_bot(_get_user_id_from_data(parsed["data"])):
		return
	
	var source: String = parsed["event"]["source"]
	var type: String = parsed["event"]["type"]
	var event_handler: EventHandler = null
	
	if not _subscribed_events.has(source):
		return
	
	if source.matchn("General"):
		type = parsed["data"]["event"]
		parsed["data"]["args"] = JSON.parse_string(parsed["data"]["args"])
	
	var event_dict: Dictionary = _subscribed_events[source][type]
	
	if not event_dict.sub_events.is_empty() and not event_dict.sub_events_data_index.is_empty():
		var keys_to_search: PackedStringArray = event_dict.sub_events_data_index.split(":")
		var current_dict: Dictionary = parsed
		var idx: int = 0
		
		while idx < keys_to_search.size():
			var key: String = keys_to_search[idx]
			
			if not current_dict.has(key):
				break
			
			if idx == keys_to_search.size() - 1:
				var value: Variant = current_dict[key]
				
				if typeof(value) == TYPE_STRING:
					type = value
					break
			
			if not typeof(current_dict.get(key)) == TYPE_DICTIONARY:
				break
			
			current_dict = current_dict[key]
			idx += 1
		
		for i in event_dict.sub_events:
			for event in i:
				if event.matchn(type):
					event_handler = event_dict.sub_events[i].new(parsed, self)
					break
			
			if event_handler:
				break
	elif not event_dict.event_handler_script == null:
		event_handler = event_dict.event_handler_script.new(parsed, self)
	
	if not event_handler:
		return
	
	event_received.emit(event_handler)


func _on_global_client_connection_closed() -> void:
	var ws = _global_client.get_socket()
	print(_get_streamer_bot_name_global(), ": disconnected with code ",ws.get_close_code(), " reason ", ws.get_close_reason(), 
			". Retrying connection...")
	attempt_reconnect(true)


func _on_global_client_connected_to_server() -> void:
	var subscription_data: Dictionary = {
		"request": "Subscribe",
		"id": _get_streamer_bot_name_global(),
		"events": _global_events
	}
	
	_global_client.send(JSON.stringify(subscription_data))
	print(_get_streamer_bot_name_global(), ": successfully connect to StreamerBot.")


func _on_global_client_message_received(message: String) -> void:
	var parsed: Dictionary = JSON.parse_string(message)
	print(message)
	
	if not parsed.has("data"):
		return
	
	match parsed["event"].type:
		"PredictionCreated":
			is_prediction_in_progress = true
		"PredictionCompleted":
			is_prediction_in_progress = false
