extends Control
class_name Seat

const SEAT_PHONG_OCCUPIED_TEXTURE: Texture = preload("res://assets/seat/seat_phong_occupied.png")
const SEAT_PHONG_VACANCY_TEXTURE: Texture = preload("res://assets/seat/seat_phong_vacancy.png")

var is_seating_pawn: bool = false:
	set = _set_is_seating_pawn

@onready var seat_sprite: TextureRect = $SeatSprite
@onready var seat_phong_sprite: TextureRect = $SeatPhongSprite


func _ready() -> void:
	is_seating_pawn = true



func _set_is_seating_pawn(value: bool) -> void:
	is_seating_pawn = value
	
	if is_seating_pawn:
		seat_phong_sprite.texture = SEAT_PHONG_OCCUPIED_TEXTURE
		return
	
	seat_phong_sprite.texture = SEAT_PHONG_VACANCY_TEXTURE
