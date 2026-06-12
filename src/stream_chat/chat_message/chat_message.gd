extends Control

signal load_finished

@onready var viewer_image: Control = $VBoxContainer/HBoxContainer/ViewerImageContainer/ViewerImage
@onready var user_name_label: Label = $VBoxContainer/HBoxContainer/MainContainer/UserNameContainer/UserNameLabel
@onready var chat_message_label: Label = $VBoxContainer/HBoxContainer/MainContainer/ChatMessageContainer/ChatMessageLabel
@onready var message_number_label: Label = $VBoxContainer/HBoxContainer/MainContainer/MiscInfoContainer/VBoxContainer/MessageNumberLabel
@onready var level_label: Label = $VBoxContainer/HBoxContainer/MainContainer/MiscInfoContainer/VBoxContainer/LevelLabel
@onready var seat_label: Label = $VBoxContainer/HBoxContainer/MainContainer/MiscInfoContainer/VBoxContainer/SeatLabel
@onready var time_sent_label: Label = $VBoxContainer/HBoxContainer/MainContainer/MiscInfoContainer/VBoxContainer/TimeSentLabel
@onready var extra_space_seperator: HSeparator = $VBoxContainer/HBoxContainer/ViewerImageContainer/ExtraSpaceSeperator
@onready var _image_material: ShaderMaterial = viewer_image.material

var _load_tracker: Dictionary[Control, bool] = {}



func _ready() -> void:
	_load_tracker = {
		user_name_label : false,
		message_number_label : false,
		level_label : false,
		seat_label : false,
		time_sent_label : false
	}
	
	for i in _load_tracker:
		i.load_finished.connect(_on_Control_load_finished, CONNECT_APPEND_SOURCE_OBJECT)
	
	chat_message_label.load_finished.connect(_on_ChatMessageLabel_load_finished)


func _process(delta: float) -> void:
	extra_space_seperator.visible = chat_message_label.get_line_count() > 1


func _get_time_formatted(time_dict: Dictionary) -> String:
	var hour: String = str(time_dict.get("hour", 0))
	var minute: String = str(time_dict.get("minute", 0))
	
	if not hour.length() == 2:
		hour = hour.insert(0, "0")
	
	if not minute.length() == 2:
		minute = minute.insert(0, "0")
	
	return hour + minute


func _get_messages_sent_formatted(messages_sent: int) -> String:
	var messages_string: String = str(messages_sent)
	
	for i in max(3 - messages_string.length(), 0):
		messages_string = messages_string.insert(0, "0")
	
	return "#" + messages_string



func initialize_message(id: int, text: String, profile_picture: Texture2D, emotes: Array[Texture2D]) -> void:
	if not is_node_ready():
		await ready
	
	user_name_label.text = ViewerDatabase.viewer_data_get_var(id, "user_name", "undefined")
	message_number_label.text = _get_messages_sent_formatted(ViewerDatabase.viewer_data_get_var(id, "messages_sent", 0))
	level_label.text = str("LVL ", ViewerDatabase.viewer_data_get_var(id, "level", -1))
	time_sent_label.text = _get_time_formatted(Time.get_datetime_dict_from_system())
	viewer_image.texture = profile_picture
	chat_message_label.text = text
	chat_message_label.emote_images = emotes



func _on_Control_load_finished(control: Control) -> void:
	_load_tracker[control] = true
	
	if not false in _load_tracker.values():
		chat_message_label.start()


func _on_ChatMessageLabel_load_finished() -> void:
	load_finished.emit()
