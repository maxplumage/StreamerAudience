@tool
extends HBoxContainer

@export var soundboard_name: String = "":
	set = set_soundboard_name
@onready var text_edit: TextEdit = get_node("TwitchSoundboardTextEdit")
@onready var label: Label = get_node("TwitchSoundboardLabel")



func _ready() -> void:
	if not Engine.is_editor_hint():
		text_edit.text_changed.connect(_on_TextEdit_text_changed)


func set_soundboard_name(new_name: String) -> void:
	soundboard_name = new_name
	label.text = soundboard_name


func _on_TextEdit_text_changed(new_text: String) -> void:
	if not Config.twitch_event_soundboard_freq.has(soundboard_name):
		print("StreamerSuite: attempted to set non-existant value for soundboard %s." % soundboard_name)
		return
	
	Config.twitch_event_soundboard_freq.set(soundboard_name, float(new_text))
