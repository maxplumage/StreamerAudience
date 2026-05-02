extends Node

signal sign_message(msg: String)

var websocket_url: String = "ws://127.0.0.1:8080/"
var message_to_send: String = ""

@onready var _client: WebSocketClient = $WebSocketClient



func _ready():
	print("Looking for Streamerbot server...")
	_connect_to_streamerbot()



func  _connect_to_streamerbot():
	var error = _client.connect_to_url(websocket_url)
	
	if error != OK:
		print("Error connecting to : %s" % [websocket_url])



func _on_websocket_client_close():
	var ws = _client.get_socket()
	print("Client disconnected with code: %s, reason %s" %[ws.get_close_code(),ws.get_close_reason()])


func _on_websocket_client_connected():
	print("Client connected to server...")
	_subscribe_to_event()


func _on_message_recieved(message):
	var parsed = JSON.parse_string(message)
	
	if parsed.has("data"):
		var event_data: Dictionary = parsed["data"]
		
		if parsed["event"].type=="ChatMessage":
			sign_message.emit("%s : %s"%[event_data["user"],event_data["message"]])
			print("Got message from %s %s" % [event_data["user"],event_data["message"]])
	
	else:
		print("Got message: %s" % parsed)


func _subscribe_to_event():
		var data_to_send = {"request": "Subscribe","id": "godot","events": {"Twitch": ["ChatMessage"]}}
		_client.send(JSON.stringify(data_to_send))
