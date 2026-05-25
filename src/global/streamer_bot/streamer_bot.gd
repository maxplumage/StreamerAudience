extends Node

signal chat_message_sent(user_name: String, id: int, message: String, is_first_words: bool)
signal reward_redeemed(user_name: String, id: int, reward_name: String, prompt: String)
signal viewer_subbed(user_name: String, id: int, tier: int, months: int)
signal viewer_followed(user_name: String, id: int)
signal viewer_donated(from: String, amount: float, currency: String)
signal present_viewers_updated(viewer_list: Array)
signal event_received(event: EventHandler)

var websocket_url: String = "ws://127.0.0.1:8080/"
var message_to_send: String = ""

var _bot_list: PackedInt32Array = [431199284, 402337290]
var _subscribed_events: Dictionary[String, Dictionary] = {}
var _present_viewers: Dictionary = {}
var _client: WebSocketClient = WebSocketClient.new()
var _reconnect_timer: Timer = Timer.new()



func _init() -> void:
	_client.connected_to_server.connect(_on_websocket_client_connected)
	_client.connection_closed.connect(_on_websocket_client_close)
	_client.message_received.connect(_on_message_recieved)
	subscribe_to_event("Twitch", "RewardRedemption", null, "data:reward:title")
	add_sub_event("Twitch", "RewardRedemption", preload("uid://w1fti5itnb4c"),
				["Cheer", "Jeer", "Complement", "Insult", "Scream", "WHAT?!", 
				"Words of Wisdom", "Words of Insanity", "Random Sound Effect"]
	)
	add_sub_event("Twitch", "RewardRedemption", preload("uid://cxxfilq2vk4od"), ["Change Chat Sound"])
	add_sub_event("Twitch", "RewardRedemption", preload("uid://clrg6pcm4ohaj"), ["Change Pawn Color"])
	add_sub_event("Twitch", "RewardRedemption", preload("uid://dx51off52ctnx"), ["Change Soundboard"])
	add_sub_event("Twitch", "RewardRedemption", preload("uid://cxxfilq2vk4od"), ["Change Default Chat Sound"])
	add_sub_event("Twitch", "RewardRedemption", preload("uid://cihn6fd0sacwj"), ["Change Seat"])
	add_sub_event("Twitch", "RewardRedemption", preload("uid://cifpcgjo0wrjh"), ["Change Seat Initials"])
	add_sub_event("Twitch", "RewardRedemption", preload("uid://dk3b1sbmtd2i5"), ["Steal Seat"])
	add_sub_event("Twitch", "RewardRedemption", preload("uid://w2ipnh5fidr2"), ["Send Viewer to Jail"])
	add_sub_event("Twitch", "RewardRedemption", preload("uid://cyv4rmlm82qvr"), ["Silence Viewer"])
	add_sub_event("Twitch", "RewardRedemption", preload("uid://cdoa64g4syswc"), ["Fund Jailed Viewer's Release"])
	
	subscribe_to_event("Twitch", "ChatMessage", preload("uid://e1i8yokjrwlv"))
	subscribe_to_event("Twitch", "Follow", preload("uid://dfbqdd62ci8f3"))
	subscribe_to_event("Twitch", "Sub", preload("uid://bs8ekyfqgwmsj"))
	subscribe_to_event("Twitch", "PredictionLocked", preload("uid://dukffwmxuefc0"))
	subscribe_to_event("General", "Donation", preload("uid://cctf3gewubdab"))
	subscribe_to_event("General", "PresentViewers", preload("uid://bcsc37apntcmu"))



func _enter_tree() -> void:
	_reconnect_timer.wait_time = 1.0
	_reconnect_timer.one_shot = true
	_reconnect_timer.timeout.connect(_on_ReconnectTimer_timeout)
	add_child(_reconnect_timer)


func _ready():
	print("StreamerBot: Looking for Streamerbot server...")
	var error = _client.connect_to_url(websocket_url)
	
	if error != OK:
		print("StreamerBot: Error connecting to ", websocket_url, ", retrying connection...")
		_reconnect_timer.start()


func  _process(delta):
	_client.poll()



func _is_bot(id: int) -> bool:
	return id in _bot_list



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
	StreamerBot.bot_say("Sorry ", redemption_data.userName, ", your reward redemption 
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
		id = "godot:req:21015"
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
	
	if not is_subscribed:
		var subscribe_request: Dictionary = {
			"request": "Subscribe",
			"id": "godot",
			"events": {source : [event]}
		}
		
		if source.matchn("General"):
			subscribe_request.events = {source: ["Custom"]}
		
		if _client.last_state == WebSocketPeer.STATE_CLOSED:
			await _client.connected_to_server
		
		_client.send(JSON.stringify(subscribe_request))



func _on_websocket_client_close():
	var ws = _client.get_socket()
	print("Client disconnected with code: ",ws.get_close_code(), " reason ", ws.get_close_reason(), 
			". Retrying connection...")
	
	_reconnect_timer.start()


func _on_websocket_client_connected():
	print("Client connected to server...")



func _on_message_recieved(message: String) -> void:
	var parsed = JSON.parse_string(message)
	#print(message)
	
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
					event_handler = event_dict.sub_events[i].new(parsed)
					break
			
			if event_handler:
				break
	elif not event_dict.event_handler_script == null:
		event_handler = event_dict.event_handler_script.new(parsed)
	
	if not event_handler:
		return
	
	event_received.emit(event_handler)


func _on_ReconnectTimer_timeout() -> void:
	var success: int = _client.connect_to_url(websocket_url)
	
	if success:
		print("StreamerBot: successfully reconnected to StreamerBot server.")
		return
	
	print("StreamerBot: failed to reconnect to server, retrying connection...")
	_reconnect_timer.start()
