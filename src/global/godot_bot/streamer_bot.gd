extends Node

signal chat_message_sent(user_name: String, id: int, message: String, is_first_words: bool)
signal reward_redeemed(user_name: String, id: int, reward_name: String, prompt: String)
signal viewer_subbed(user_name: String, id: int, tier: int, months: int)
signal viewer_followed(user_name: String, id: int)
signal viewer_donated(from: String, amount: float, currency: String)
signal present_viewers_updated(viewer_list: Array)

var websocket_url: String = "ws://127.0.0.1:8080/"
var message_to_send: String = ""

var _bot_list: PackedInt32Array = [431199284, 402337290]
var _subscribed_events: Dictionary[String, Array] = {
	twitch = [
		"ChatMessage",
		"FirstWords",
		"RewardRedemption",
		"Sub",
		"Follow",
	],
	general = [
		"Custom"
	]
}
var _present_viewers: Dictionary = {}
var _last_redemption_data: Dictionary = {}
var _client: WebSocketClient = WebSocketClient.new()
var _reconnect_timer: Timer = Timer.new()



func _init() -> void:
	_client.connected_to_server.connect(_on_websocket_client_connected)
	_client.connection_closed.connect(_on_websocket_client_close)
	_client.message_received.connect(_on_message_recieved)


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



func _subscribe_to_events() -> void:
	var data_to_send = {
		request = "Subscribe",
		id = "godot",
		events = _subscribed_events
	}
	
	_client.send(JSON.stringify(data_to_send))


func _is_bot(id: int) -> bool:
	return id in _bot_list


func _get_user_id_from_data(event_data: Dictionary) -> int:
	if event_data.has("user"):
		return int(event_data["user"].id)
	
	if event_data.has("user_id"):
		return int(event_data["user_id"])
	
	return -1



func refund_reward(...rejection_reason) -> void:
	var redemption_dict: Dictionary = _last_redemption_data.duplicate(true)
	redemption_dict.reason = rejection_reason
	var dict: Dictionary = {
	  request = "DoAction",
	  action = {
		id = "e2815619-24a3-4814-9645-fbfbf0ea12b2",
		name = "Bot Action: Refund Reward"
		},
		args = redemption_dict,
		id = "godot:req:21015"
	}
	
	print("StreamerBot: refunded ", _last_redemption_data.reward, " from ", 
			_last_redemption_data.userName, "[", _last_redemption_data.userId,"] with input",
					_last_redemption_data.rawInput, ". Reason: ", rejection_reason)
	bot_say("Sorry ", _last_redemption_data.userName, ", your reward redemption 
			was rejected for the following: ", "".join(rejection_reason))
	_client.send(JSON.stringify(dict))


func bot_say(...message) -> void:
	var dict: Dictionary = {
		request = "DoAction",
		action = {
			id = "70108069-3e56-4af9-9f51-08953d45b5c0",
			name = "Bot Action: Say"
		},
		args = {message = "".join(message)},
		id = "godot:req:21015"
	}
	_client.send(JSON.stringify(dict))



func _on_websocket_client_close():
	var ws = _client.get_socket()
	print("Client disconnected with code: ",ws.get_close_code(), " reason ", ws.get_close_reason(), 
			". Retrying connection...")
	
	_reconnect_timer.start()


func _on_websocket_client_connected():
	print("Client connected to server...")
	_subscribe_to_events()


func _on_message_recieved(message):
	var parsed = JSON.parse_string(message)
	
	if parsed.has("data"):
		var event_data: Dictionary = parsed["data"]
		var sorted_data: Dictionary = {}
		
		if _is_bot(_get_user_id_from_data(event_data)):
			return
		
		match parsed["event"].type:
			"ChatMessage":
				sorted_data.name = event_data["user"].name
				sorted_data.id = int(event_data["user"].id)
				sorted_data.message = event_data["message"].message
				
				chat_message_sent.emit(
					sorted_data.name,
					sorted_data.id, 
					sorted_data.message, 
					false
				)
				print(sorted_data.name, "[", sorted_data.id, "]: ", sorted_data.message)
			"FirstWords":
				sorted_data.name = event_data["user"].name
				sorted_data.id = int(event_data["user"].id)
				sorted_data.message = event_data["message"].message
				
				chat_message_sent.emit(
					sorted_data.name,
					sorted_data.id, 
					sorted_data.message, 
					true
				)
				print(sorted_data.name, "[", sorted_data.id, "]: ", sorted_data.message, " (First words!)")
			"RewardRedemption":
				sorted_data.name = event_data["user_name"]
				sorted_data.id = int(event_data["user_id"])
				sorted_data.reward = event_data["reward"].title
				sorted_data.input = event_data["user_input"]
				
				_last_redemption_data = {
					userId = sorted_data.id,
					userName = sorted_data.name,
					reward = sorted_data.reward,
					rewardId = event_data["reward"].id,
					redemptionId = event_data["id"],
					rawInput = sorted_data.input
				}
				
				reward_redeemed.emit(
					sorted_data.name, 
					sorted_data.id, 
					sorted_data.reward,
					sorted_data.input
				)
				
				print(sorted_data.name, "[", sorted_data.id, "] has redeemed ", sorted_data.reward, " with input ", sorted_data.input)
			"Follow":
				sorted_data.name = event_data["user_name"]
				sorted_data.id = int(event_data["user_id"])
				viewer_followed.emit(sorted_data.name, sorted_data.id)
				print(sorted_data.name, "[", sorted_data.id, "] has followed your channel!")
			"Sub":
				sorted_data.name = event_data["user"].name
				sorted_data.id = int(event_data["user"].id)
				sorted_data.tier = int(event_data["sub_tier"]) / 1000 if not event_data["is_prime"] else 0
				sorted_data.duration = int(event_data["duration_months"]) 
				
				viewer_subbed.emit(
					sorted_data.name, 
					sorted_data.id,
					sorted_data.tier,
					sorted_data.duration
				)
				print(sorted_data.name, "[", sorted_data.id, "] has subbed with tier ", 
						sorted_data.tier if not sorted_data.tier == 0 else "prime", 
						" for ", sorted_data.duration, " months!")
			"Custom":
				var custom_event: String = event_data["event"]
				var args: Dictionary = JSON.parse_string(event_data["args"])
				
				match custom_event:
					"PresentViewers":
						_present_viewers.clear()
						
						for i in args:
							if _is_bot(int(i)):
								continue
							
							_present_viewers[int(i)] = args[i]
						
						present_viewers_updated.emit(_present_viewers)
					"Donation":
						sorted_data.from = args["from"]
						sorted_data.amount = float(args["amount"])
						sorted_data.currency = args["currency"]
						
						viewer_donated.emit(
							sorted_data.from, 
							sorted_data.amount, 
							sorted_data.currency
						)
						
						print("Received ", sorted_data.amount, " ", sorted_data.currency, 
							" donation from ", sorted_data.from, "!")
	
	#print("Got message: %s" % parsed)


func _on_ReconnectTimer_timeout() -> void:
	var success: int = _client.connect_to_url(websocket_url)
	
	if success:
		print("StreamerBot: successfully reconnected to StreamerBot server.")
		return
	
	print("StreamerBot: failed to reconnect to server, retrying connection...")
	_reconnect_timer.start()
