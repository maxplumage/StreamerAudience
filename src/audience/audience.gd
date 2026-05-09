@tool
extends VBoxContainer

const ROW: PackedScene = preload("res://src/audience/row/row.tscn")

@export_range(1, 999) var rows: int = 1:
	set = set_rows
@export_range(1, 999) var seats_per_row : int = 32:
	set = set_seats_per_row

var _is_updating: bool = false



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
	elif rows_current < rows:
		for i in rows - rows_current:
			add_child(ROW.instantiate())
	
	for i in get_children():
		i.set_seats(seats_per_row)
	
	_is_updating = false



func set_rows(amount: int) -> void:
	rows = amount
	_update_rows()


func set_seats_per_row(amount: int) -> void:
	seats_per_row = amount
	_update_rows()
