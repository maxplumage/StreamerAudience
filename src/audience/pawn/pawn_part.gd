@tool
extends Control
class_name PawnPart

@export var color: Color = Color(1.0, 1.0, 1.0, 1.0):
	set = set_color

@onready var base: TextureRect = $Base
@onready var rim_light: TextureRect = $RimLight
@onready var base_light: TextureRect = $BaseLight


func set_color(new_color: Color) -> void:
	if not is_node_ready():
		await ready
	
	color = new_color
	base.modulate = color
	base_light.modulate = Color(color, 0.25)
	rim_light.modulate = Color.WHITE.blend(Color(color, 0.4))

func set_part_scale(new_scale: Vector2) -> void:
	for i: Control in get_children():
		i.scale = new_scale
