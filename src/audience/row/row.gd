@tool
extends VBoxContainer

const PAWN: PackedScene = preload("res://src/audience/pawn/pawn.tscn")
const SEAT: PackedScene = preload("res://src/audience/seat/seat.tscn")

var seats: int = 0:
	set = set_seats

@onready var seats_container: HBoxContainer = $SeatsContainer
@onready var pawns_container: HBoxContainer = $PawnsContainer



func _ready() -> void:
	if Engine.is_editor_hint():
		for i in seats:
			seats_container.add_child(SEAT.instantiate())
			pawns_container.add_child(PAWN.instantiate())



func seat_viewer(viewer: Viewer, seat_idx: int) -> bool:
	if is_seat_occupied(seat_idx):
		return false
	
	var seat: Seat = get_seat_at_index(seat_idx)
	var pawn: Pawn = get_pawn_in_seat(seat_idx)
	
	pawn.viewer = viewer
	seat.viewer = viewer
	return true


func eject_viewer(viewer: Viewer) -> bool:
	var seated: Array[Viewer] = get_seated()
	
	for i: int in seated.size():
		var seated_viewer: Viewer = seated[i]
		
		if seated_viewer:
			if seated_viewer == viewer:
				var pawn: Pawn = get_pawn_in_seat(i)
				var seat: Seat = get_seat_at_index(i)
				
				pawn.set_viewer(null)
				seat.viewer = null
				return true
	
	return false



func set_seats(amount : int) -> void:
	if not is_inside_tree():
		await ready
	
	if amount > seats:
		for i in amount - seats:
			var new_pawn: Pawn = PAWN.instantiate()
			
			seats_container.add_child(SEAT.instantiate())
			pawns_container.add_child(new_pawn)
	elif amount < seats:
		for i in seats - amount:
			get_seat_at_index(i).queue_free()
			get_pawn_in_seat(i).queue_free()
	
	seats = amount



func get_seat_at_index(idx: int) -> Seat:
	return seats_container.get_child(idx)


func get_pawn_in_seat(seat_idx: int) -> Pawn:
	return pawns_container.get_child(seat_idx)


func get_seated() -> Array[Viewer]:
	var seated: Array[Viewer] = []
	
	for i: Pawn in pawns_container.get_children():
		seated.append(i.viewer)
	
	return seated


func is_seat_occupied(seat_idx: int) -> bool:
	return not get_pawn_in_seat(seat_idx).viewer == null
