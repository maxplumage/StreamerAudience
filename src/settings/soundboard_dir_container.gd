extends HBoxContainer

@onready var soundboard_dir_line_edit: LineEdit = $SoundboardDirLineEdit
@onready var soundboard_change_dir_button: Button = $SoundboardChangeDirButton
@onready var file_dialog: FileDialog = $FileDialog



func _ready() -> void:
	soundboard_change_dir_button.pressed.connect(_on_SoundboardChangeDirButton_pressed)
	file_dialog.dir_selected.connect(_on_FileDialog_dir_selected)


func _on_SoundboardChangeDirButton_pressed() -> void:
	file_dialog.popup_centered()


func _on_FileDialog_dir_selected(dir: String) -> void:
	soundboard_dir_line_edit.text = dir
	Config.soundboard_dir = dir
	SoundboardLoader.soundboard_dir = dir
	SoundboardLoader.reload_dir()
