extends Control
class_name Pawn

signal viewer_changed(viewer_dict)

var viewer: Dictionary = {
	id = -1,
	name = ""
}:
	set = set_viewer
var customizations: Dictionary[String, Resource] = {}

@onready var pawn_sprite: TextureRect = $PawnSprite
@onready var pawn_phong_sprite: TextureRect = $PawnPhongSprite
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D



func set_viewer(new_dict: Dictionary) -> void:
	viewer = new_dict
	pawn_sprite.visible = not viewer.id == -1
	pawn_phong_sprite.visible = not viewer.id == -1
	viewer_changed.emit(viewer)


func is_speaking() -> bool:
	return audio_stream_player_2d.is_playing()
