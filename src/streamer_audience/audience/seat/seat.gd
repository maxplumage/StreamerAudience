extends Control
class_name Seat

const SEAT_RIM_LIGHTING_OCCUPIED_TEXURE: Texture = preload("res://assets/seat/seat_rim_occupied.png")
const SEAT_RIM_LIGHTING_VACANCY_TEXURE: Texture = preload("res://assets/seat/seat_rim_vacancy.png")

var viewer: Viewer = null:
	set = set_viewer

@onready var seat_sprite: TextureRect = $SeatSprite
@onready var seat_rim_lighting_sprite: TextureRect = $SeatRimLightingSprite
@onready var seat_number_label: Label = $SeatNumberLabel
@onready var seat_initials_label: Label = $SeatInitialsLabel


func _ready() -> void:
	seat_number_label.text = str(get_index() + 1)
	
	if get_index() + 1 < 10:
		seat_number_label.text = seat_number_label.text.insert(0, "0")



func set_viewer(new_viewer: Viewer) -> void:
	if viewer == new_viewer:
		return
	
	if viewer:
		viewer.tree_exiting.disconnect(_on_Viewer_tree_exiting)
	
	viewer = new_viewer
	
	if viewer:
		seat_rim_lighting_sprite.texture = SEAT_RIM_LIGHTING_OCCUPIED_TEXURE
		seat_initials_label.visible = true
		seat_initials_label.text = ViewerDatabase.viewer_data_get_var(viewer.id, "seat_initials", "nil")
		viewer.tree_exiting.connect(_on_Viewer_tree_exiting)
		return
	
	seat_rim_lighting_sprite.texture = SEAT_RIM_LIGHTING_VACANCY_TEXURE
	seat_initials_label.visible = false



func _on_Viewer_tree_exiting() -> void:
	viewer = null
