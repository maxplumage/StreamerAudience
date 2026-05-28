@tool
extends VBoxContainer
class_name Audience

const ROW: PackedScene = preload("res://src/audience/row/row.tscn")

@export_range(1, 999) var rows: int = 1:
	set = set_rows
@export_range(1, 999) var seats_per_row : int = 32:
	set = set_seats_per_row

var _is_updating: bool = false
var _seats: Dictionary[int, Array] = {}



func _ready() -> void:
	_update_rows()


func _update_rows() -> void:
	if not is_inside_tree():
		await ready
	
	if _is_updating:
		return
	
	_is_updating = true
	await get_tree().process_frame
	
	var rows_current: int = get_child_count()
	
	if rows_current > rows:
		for i in rows_current - rows:
			get_child(i).queue_free()
			_seats.erase(i)
	elif rows_current < rows:
		for i in rows - rows_current:
			add_child(ROW.instantiate())
			_seats[i] = []
	
	for i in get_children():
		i.set_seats(seats_per_row)
		_seats[i.get_index()].resize(seats_per_row)
	
	_is_updating = false



func seat_viewer(viewer: Viewer, row: int = -1, seat: int = -1) -> void:
	if is_viewer_seated(viewer) or viewer == null:
		return
	
	var seat_success: bool = false
	
	if row == -1 or seat == -1:
		var available_seats: Dictionary[int, Array] = get_available_seats()
		row = randi_range(0, available_seats.size() - 1)
		seat = randi_range(0, available_seats[row].size() - 1)
		seat_success = get_child(row).seat_viewer(viewer, seat)
		
		if seat_success:
			_seats[row][seat] = viewer
			set_viewer_soundboard_panning(viewer, seat)
	else:
		seat_success = get_child(row).seat_viewer(viewer, seat)
		
		if seat_success:
			_seats[row][seat] = viewer
			set_viewer_soundboard_panning(viewer, seat)
	
	if not seat_success:
		print("Audience: could not seat viewer ", viewer.name, " in row ", row, 
				" at seat ", seat, ". Likely occupied.")


func eject_viewer(row: int, seat: int) -> void:
	var viewer_in_seat: Viewer = _seats[row][seat]
	
	if viewer_in_seat == null:
		return
	
	get_child(row).eject_viewer(viewer_in_seat)
	viewer_in_seat.set_soundboard_panning(0.0)
	_seats[row][seat] = null



func set_rows(amount: int) -> void:
	rows = amount
	_update_rows()


func set_seats_per_row(amount: int) -> void:
	seats_per_row = amount
	_update_rows()


func set_viewer_soundboard_panning(viewer: Viewer, seat: int) -> void:
	if seat == seats_per_row - 1:
		seat += 1
	
	var pan: float = -1.0 + ((float(seat) / float(seats_per_row)) * 2.0)
	viewer.set_soundboard_panning(pan)

func get_available_seats() -> Dictionary:
	var available_seats: Dictionary[int, Array] = {}
	
	
	for row in _seats:
		for seat: int in _seats[row].size():
			if _seats[row][seat] == null:
				if not available_seats.get(row):
					available_seats[row] = []
				
				available_seats[row].append(seat)
	
	return available_seats


func get_pawn_in_seat(row: int, seat: int) -> Pawn:
	if not row in range(0, get_child_count()):
		return null
	
	return get_child(row).get_pawn_in_seat(seat)


func get_seat_at_index(row: int, seat: int) -> Seat:
	if not row in range(0, get_child_count()):
		return null
	
	return get_child(row).get_seat_at_index(seat)


func get_viewer_seat_index(viewer: Viewer) -> Array[int]:
	for row in _seats:
		for seat in _seats[row].size():
			if _seats[row][seat] == viewer:
				return [row, seat]
	
	return []


func is_seat_available(row: int, seat: int) -> bool:
	if not _seats.has(row):
		return false
	
	if seat > _seats[row].size() - 1:
		return false
	
	return _seats[row][seat] == null


func is_viewer_seated(viewer: Viewer) -> bool:
	for i in _seats:
		if viewer in _seats[i]:
			return true
	
	return false
