extends HBoxContainer

@onready var websocket_ip_line_edit: LineEdit = $WebsocketIPLineEdit




func _ready() -> void:
	websocket_ip_line_edit.text = Config.streamerbot_websocket_ip
	websocket_ip_line_edit.text_submitted.connect(_on_WebsocketIPTextEdit_text_submitted)


func _on_WebsocketIPTextEdit_text_submitted(new_text: String) -> void:
	var instances: Array[StreamerBot] = StreamerBot.get_streamer_bot_instances()
	
	Config.streamerbot_websocket_ip = new_text
	StreamerBot.websocket_url = str("ws://", new_text, "/")
	
	for i in instances:
		i.attempt_reconnect()
	
	instances.front().attempt_reconnect(true)
