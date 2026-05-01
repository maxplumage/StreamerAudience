extends Control
class_name Seat

const SEAT_PHONG_OCCUPIED_TEXTURE: Texture = preload("res://assets/seat/seat_phong_occupied.png")
const SEAT_PHONG_VACANCY_TEXTURE: Texture = preload("res://assets/seat/seat_phong_vacancy.png")

var _pawn_in_seat: Pawn = null:
	set = _set_pawn_in_seat

@onready var seat_sprite: TextureRect = $SeatSprite
@onready var seat_phong_sprite: TextureRect = $SeatPhongSprite



func _set_pawn_in_seat(new_pawn: Pawn) -> void:
	_pawn_in_seat = new_pawn
	
	if _pawn_in_seat:
		seat_phong_sprite.texture = SEAT_PHONG_OCCUPIED_TEXTURE
		_pawn_in_seat.global_position = global_position
		return
	
	seat_phong_sprite.texture = SEAT_PHONG_VACANCY_TEXTURE


func is_occupied() -> bool:
	return not _pawn_in_seat == null


func get_pawn_in_seat() -> Pawn:
	return _pawn_in_seat
