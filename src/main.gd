extends Node

const ViewerScene: PackedScene = preload("uid://dfbl2f24x38c8")

@onready var audience: Audience = $Audience
@onready var camera_2d: Camera2D = $Camera2D
@onready var viewers: Node = $Viewers



func _ready() -> void:
	StreamerBot.present_viewers_updated.connect(_on_StreamerBot_present_viewers_updated)
	StreamerBot.reward_redeemed.connect(_on_StreamerBot_reward_redeemed)
	await get_tree().process_frame
	await get_tree().process_frame
	
	var test: Viewer = ViewerScene.instantiate()
	test.id = 1
	viewers.add_child(test)
	audience.seat_viewer(test, 0, 15)



func get_viewer_by_name(user_name: String) -> Viewer:
	for i in viewers.get_children():
		if i.name.begins_with(user_name):
			return i
	
	return null


func _on_StreamerBot_present_viewers_updated(present_viewers: Dictionary) -> void:
	for i in present_viewers:
		if not ViewerDatabase.has_viewer(i):
			ViewerDatabase.viewer_data_initiailze(i, present_viewers[i])
		
		var viewer_node_string: String = str(present_viewers[i], "[", i, "]")
		var viewer_node: Viewer = viewers.get_node_or_null(viewer_node_string)
		
		if not viewer_node:
			viewer_node = ViewerScene.instantiate()
			viewer_node.name = viewer_node_string
			viewer_node.id = i
			viewers.add_child(viewer_node)
			audience.seat_viewer(viewer_node)


func _on_StreamerBot_reward_redeemed(user_name: String, user_id: int, reward: String, input: String) -> void:
	match reward:
		"Silence Viewer":
			var viewer_to_silence: Viewer = get_viewer_by_name(input)
			
			if not viewer_to_silence:
				StreamerBot.refund_reward("user with name ", input, " not found.")
				return
			
			viewer_to_silence.silence(15)
			StreamerBot.bot_say(input, " was silenced by ", user_name, "!")
		"Send Viewer to Jail":
			var viewer_to_jail: Viewer = get_viewer_by_name(input)
			
			if not viewer_to_jail:
				StreamerBot.refund_reward("user with name ", input, " not found.")
				return
			
			viewer_to_jail.is_jailed = true
			viewer_to_jail.silence(900)
			StreamerBot.bot_say(input, " was sent to jail by ", user_name, "!")
			
		"Change Seat":
			var seat_row_pair: PackedStringArray = input.split(",")
			var row: int = int(seat_row_pair[0]) - 1
			var seat: int = int(seat_row_pair[1]) - 1
			
			if not audience.is_seat_available(row, seat):
				StreamerBot.refund_reward("seat ", seat + 1, " in row ", row + 1, 
							" is either occupied or does not exist.")
				return
			
			var viewer: Viewer = get_viewer_by_name(user_name)
			var previous_seat: Array = audience.get_viewer_seat_index(viewer)
			
			if not previous_seat.is_empty():
				audience.eject_viewer(previous_seat[0], previous_seat[1])
			
			audience.seat_viewer(viewer, row, seat)
		"Steal Seat":
			var viewer_to_eject: Viewer = get_viewer_by_name(input)
			var viewer_thief: Viewer = get_viewer_by_name(user_name)
			
			if not viewer_to_eject:
				StreamerBot.refund_reward("viewer with name ", input, " not found.")
				return
			
			if not audience.is_viewer_seated(viewer_to_eject):
				StreamerBot.refund_reward("viewer ", input, " does not have a seat.")
				return
			
			var seat_row_pair: Array[int] = audience.get_viewer_seat_index(viewer_to_eject)
			var row: int = seat_row_pair[0]
			var seat: int = seat_row_pair[1]
			
			if audience.is_viewer_seated(viewer_thief):
				var thief_seat_row_pair: Array[int] = audience.get_viewer_seat_index(viewer_thief)
				var row_thief: int = thief_seat_row_pair[0]
				var seat_thief: int = thief_seat_row_pair[1]
				
				audience.eject_viewer(row_thief, seat_thief)
			
			audience.eject_viewer(row, seat)
			audience.seat_viewer(viewer_thief, row, seat)
			StreamerBot.bot_say(user_name, " has successfully stolen ", input, "'s seat!")
