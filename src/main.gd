extends Node

const ViewerScene: PackedScene = preload("uid://dfbl2f24x38c8")

@onready var audience: Audience = $Audience
@onready var camera_2d: Camera2D = $Camera2D
@onready var viewers: Node = $Viewers
@onready var global_soundboard: AudioEmitter = $GlobalSoundboard



func _ready() -> void:
	StreamerBot.event_received.connect(_on_StreamerBot_event_received)
	await get_tree().process_frame
	await get_tree().process_frame
	
	var test: Viewer = ViewerScene.instantiate()
	test.id = 1
	test.name = "bitch[8675309]"
	viewers.add_child(test)
	test.silence(999)
	audience.seat_viewer(test, 0, 15)


func handle_viewer(id: int, user_name: String) -> Viewer:
	if not ViewerDatabase.has_viewer(id):
		ViewerDatabase.viewer_data_initiailze(id, user_name)
	
	var viewer_node_string: String = str(user_name, "[", id, "]")
	var viewer_node: Viewer = viewers.get_node_or_null(viewer_node_string)
	
	if not viewer_node:
		viewer_node = ViewerScene.instantiate()
		viewer_node.name = viewer_node_string
		viewer_node.id = id
		viewers.add_child(viewer_node)
		audience.seat_viewer(viewer_node)
		return viewer_node
	
	return null



func play_sound_global(category: String) -> void:
	global_soundboard.play_sound(AudioEmitter.PlayerType.NORMAL, category)


func play_sound_donation(amount: float) -> void:
	global_soundboard.play_sound_donation(amount)



func get_viewer_by_name(user_name: String) -> Viewer:
	for i in viewers.get_children():
		if i.name.begins_with(user_name):
			return i
	
	return null


func get_viewer_id(viewer_name: String) -> int:
	var viewer: Viewer = get_viewer_by_name(viewer_name)
	
	if not viewer:
		return -1
	
	return viewer.id


func get_viewer_nodes() -> Array:
	return viewers.get_children()



func _on_StreamerBot_event_received(event: EventHandler) -> void:
	event.root = self
	event.handle_event()
