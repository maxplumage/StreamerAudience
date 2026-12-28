extends Window


@onready var close_program_button: Button = $PanelContainer/VBoxContainer/CloseProgramButton



func _ready() -> void:
	close_program_button.pressed.connect(_on_CloseProgramButton_pressed)


func _on_CloseProgramButton_pressed() -> void:
	get_tree().quit()
