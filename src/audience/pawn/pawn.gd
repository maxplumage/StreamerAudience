extends Control
class_name Pawn

var viewer: Dictionary = {
	id = -1,
	name = ""
}
var customizations: Dictionary[String, Resource] = {}

@onready var pawn_sprite: TextureRect = $PawnSprite
@onready var pawn_phong_sprite: TextureRect = $PawnPhongSprite
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func is_speaking() -> bool:
	return audio_stream_player_2d.is_playing()
