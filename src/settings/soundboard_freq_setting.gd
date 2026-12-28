@tool
extends PanelContainer

@export var soundboard_name: String = "SampleText":
	set = set_soundboard_name

@onready var soundboard_visibility_button: Button = $MarginContainer/VBoxContainer/SoundboardBaseContainer/SoundboardVisibilityButton
@onready var soundboard_name_label: Label = $MarginContainer/VBoxContainer/SoundboardBaseContainer/SoundboardNameLabel
@onready var chat_freq_spin_box: SpinBox = $MarginContainer/VBoxContainer/SoundboardSettingsContainer/ChatFreqContainer/ChatFreqSpinBox
@onready var sanity_adj_spin_box: SpinBox = $MarginContainer/VBoxContainer/SoundboardSettingsContainer/SanityAdjContainer/SanityAdjSpinBox
@onready var alignment_adj_spin_box: SpinBox = $MarginContainer/VBoxContainer/SoundboardSettingsContainer/AlignmentAdjContainer/AlignmentAdjSpinBox
@onready var soundboard_settings_container: VBoxContainer = $MarginContainer/VBoxContainer/SoundboardSettingsContainer
@onready var h_separator: HSeparator = $MarginContainer/VBoxContainer/HSeparator



func _ready() -> void:
	soundboard_visibility_button.toggled.connect(
		_on_SoundboardVisibilityButton_toggled
	)
	chat_freq_spin_box.value_changed.connect(
		_on_SpinBox_value_changed.bind("chat_frequency_adjustment")
	)
	sanity_adj_spin_box.value_changed.connect(
		_on_SpinBox_value_changed.bind("sanity_adjustment")
	)
	alignment_adj_spin_box.value_changed.connect(
		_on_SpinBox_value_changed.bind("alignment_adjustment")
	)
	
	if Engine.is_editor_hint():
		return
	
	if not Config.twitch_event_soundboard_freq.has(soundboard_name):
		return
	
	var soundboard_dict: Dictionary = Config.twitch_event_soundboard_freq.get(soundboard_name)
	
	chat_freq_spin_box.value = soundboard_dict.get("chat_frequency_adjustment", 0.0)
	sanity_adj_spin_box.value = soundboard_dict.get("sanity_adjustment", 0.0)
	alignment_adj_spin_box.value = soundboard_dict.get("alignment_adjustment", 0.0)



func set_soundboard_name(new_name: String) -> void:
	soundboard_name = new_name
	
	if not is_node_ready():
		await ready
	
	soundboard_name_label.text = soundboard_name



func _on_SoundboardVisibilityButton_toggled(is_toggled: bool) -> void:
	if is_toggled:
		soundboard_visibility_button.text = "v"
		soundboard_settings_container.visible = true
		h_separator.visible = true
	else:
		soundboard_visibility_button.text = "<"
		soundboard_settings_container.visible = false
		h_separator.visible = false


func _on_SpinBox_value_changed(new_value: float, value_to_change: String) -> void:
	if not Config.twitch_event_soundboard_freq.has(soundboard_name):
		print("StreamerSuite: attempt to set value for non-existent soundboard %s." % soundboard_name)
		return
	
	var soundboard_dict: Dictionary = Config.twitch_event_soundboard_freq.get(soundboard_name)
	soundboard_dict.set(value_to_change, new_value)
