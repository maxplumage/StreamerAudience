extends Window

var _output_reader: OutputReader = preload("res://src/console/output_reader.gd").new()
@onready var v_box_container: VBoxContainer = $PanelContainer/ScrollContainer/VBoxContainer
@onready var scroll_container: ScrollContainer = $PanelContainer/ScrollContainer


func _ready() -> void:
	OS.add_logger(_output_reader)
	_output_reader.message_received.connect(_on_OutputReader_message_received)
	await get_tree().create_timer(0.1)
	print("AAAAAAAAHHHHHHHHHHHHHHHH")


func _on_OutputReader_message_received(message: String, is_error: bool) -> void:
	var label: Label = Label.new()
	
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.text = str("(", Time.get_time_string_from_system(), ") ", message)
	v_box_container.add_child(label)
	await get_tree().process_frame
	scroll_container.ensure_control_visible(label)
