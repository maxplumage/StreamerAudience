extends Node

signal chat_message_sent(user_name: String, id: int, message: String, is_first_words: bool)
signal reward_redeemed(user_name: String, id: int, reward_name: String, prompt: String)
signal viewer_subbed(user_name: String, id: int, tier: int, months: int)
signal viewer_followed(user_name: String, id: int)
signal viewer_tipped(user_name: String, id: int, amount: float)

var websocket_url: String = "ws://127.0.0.1:8080/"
var message_to_send: String = ""

var _subscribed_events: Dictionary[String, Array] = {
	twitch = [
		"ChatMessage",
		"FirstWords",
		"RewardRedemption",
		"Sub",
		"Follow",
		"PresentViewers"
	]
}
var _present_viewers: Dictionary = {}
var _client: WebSocketClient = WebSocketClient.new()



func _init() -> void:
	_client.connected_to_server.connect(_on_websocket_client_connected)
	_client.connection_closed.connect(_on_websocket_client_close)
	_client.message_received.connect(_on_message_recieved)


func _ready():
	print("Looking for Streamerbot server...")
	var error = _client.connect_to_url(websocket_url)
	
	if error != OK:
		print("Error connecting to : %s" % [websocket_url])


func  _process(delta):
	_client.poll()



func _subscribe_to_events() -> void:
	var data_to_send = {
		request = "Subscribe",
		id = "godot",
		events = _subscribed_events
	}
	
	_client.send(JSON.stringify(data_to_send))


func _on_websocket_client_close():
	var ws = _client.get_socket()
	print("Client disconnected with code: %s, reason %s" %[ws.get_close_code(),ws.get_close_reason()])


func _on_websocket_client_connected():
	print("Client connected to server...")
	_subscribe_to_events()


func _on_message_recieved(message):
	var parsed = JSON.parse_string(message)
	
	if parsed.has("data"):
		var event_data: Dictionary = parsed["data"]
		
		match parsed["event"].type:
			"ChatMessage":
				chat_message_sent.emit(
					event_data["user"].name,
					event_data["user"].id, 
					event_data["message"], 
					false
				)
			"FirstWords":
				chat_message_sent.emit(
					event_data["user"].name,
					event_data["user"].id, 
					event_data["message"], 
					true
				)
			"RewardRedemption":
				reward_redeemed.emit(
					event_data["user_name"], 
					event_data["user_id"], 
					event_data["reward"].title,
					event_data["reward"].prompt
				)
			"Follow":
				viewer_followed.emit(event_data["user_name"], event_data["user_id"])
			"Sub":
				viewer_subbed.emit(
					event_data["user"].name, 
					event_data["user"].id,
					event_data["sub_tier"],
					event_data["duration_months"]
				)
	
	print("Got message: %s" % parsed)
