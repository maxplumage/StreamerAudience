extends Node
class_name Seat

var _pawn_in_seat: Pawn = null:
	set = _set_pawn_in_seat



func _set_pawn_in_seat(new_pawn: Pawn) -> void:
	_pawn_in_seat = new_pawn
	
	if _pawn_in_seat:
		return


func is_occupied() -> bool:
	return not _pawn_in_seat == null


func get_pawn_in_seat() -> Pawn:
	return _pawn_in_seat
