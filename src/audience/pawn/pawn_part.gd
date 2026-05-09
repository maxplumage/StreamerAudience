extends Control
class_name PawnPart



func set_part_scale(new_scale: Vector2) -> void:
	for i: Control in get_children():
		i.scale = new_scale
