extends HBoxContainer

@onready var chat_message_freq_spin_box: SpinBox = $ChatMessageFreqSpinBox



func _ready() -> void:
	chat_message_freq_spin_box.value = Config.twitch_event_chat_message_freq
	chat_message_freq_spin_box.value_changed.connect(_on_SpinBox_value_changed)


func _on_SpinBox_value_changed(new_value: float) -> void:
	Config.twitch_event_chat_message_freq = new_value
