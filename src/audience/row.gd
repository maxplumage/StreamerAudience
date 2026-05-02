@tool
extends VBoxContainer

const PAWN: PackedScene = preload("res://src/audience/pawn/pawn.tscn")
const SEAT: PackedScene = preload("res://src/audience/seat/seat.tscn")

var seats: int = 0:
	set = set_seats
var _pawns_seated: int = 0

@onready var seats_container: HBoxContainer = $SeatsContainer
@onready var pawns_container: HBoxContainer = $PawnsContainer



func _ready() -> void:
	for i in seats:
		seats_container.add_child(SEAT.instantiate())
		
		if Engine.is_editor_hint():
			pawns_container.add_child(PAWN.instantiate())


func set_seats(amount : int) -> void:
	if not is_inside_tree():
		await ready
	
	if amount > seats:
		for i in amount - seats:
			seats_container.add_child(SEAT.instantiate())
			
			if Engine.is_editor_hint():
				pawns_container.add_child(PAWN.instantiate())
	elif amount < seats:
		for i in seats - amount:
			seats_container.get_child(i).queue_free()
			
			if Engine.is_editor_hint():
				pawns_container.get_child(i).queue_free()
	
	seats = amount
