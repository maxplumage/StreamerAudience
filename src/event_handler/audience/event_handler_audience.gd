extends EventHandler
class_name EventHandlerAudience

var user_name: String = ""
var user_id: int = -1
var input: String = ""


func _notification(what: int) -> void:
	if what == NOTIFICATION_SETUP:
		user_name = get_message_user_name()
		user_id = get_message_user_id()
		input = data_get("data:user_input", "")



func handle_viewer(user_id: int, user_name: String) -> Viewer:
	return root.handle_viewer(user_id, user_name)


func seat_viewer(viewer: Viewer, row: int = -1, seat: int = -1) -> void:
	get_audience().seat_viewer(viewer, row, seat)


func eject_viewer(row: int, seat: int) -> void:
	get_audience().eject_viewer(row, seat)


func play_sound_global(category: String) -> void:
	root.play_sound_global(category)


func play_sound_donation(amount: float) -> void:
	root.play_sound_donation(amount)



func get_audience() -> Audience:
	return root.audience


func get_message_user_name() -> String:
	var user_name: String = data_get("data:user:name", "")
	
	if user_name.is_empty():
		user_name = data_get("data:user_name", "")
	
	return user_name


func get_message_user_id() -> int:
	var user_id: int = int(data_get("data:user:id", -1))
	
	if user_id == -1:
		user_id = int(data_get("data:user_id", -1))
	
	return user_id


func get_viewer_nodes() -> Array:
	return root.get_viewer_nodes()


func get_pawn_at_seat(row: int, seat: int) -> Pawn:
	return get_audience().get_pawn_in_seat(row, seat)


func get_seat_at_index(row: int, seat: int) -> Seat:
	return get_audience().get_seat_at_index(row, seat)


func get_viewer_seat_index(viewer: Viewer) -> Array[int]:
	return get_audience().get_viewer_seat_index(viewer)


func is_seat_available(row: int, seat: int) -> bool:
	return get_audience().is_seat_available(row, seat)


func is_viewer_seated(viewer: Viewer) -> bool:
	return get_audience().is_viewer_seated(viewer)


func get_viewer(user_name: String) -> Viewer:
	return root.get_viewer_by_name(user_name)
