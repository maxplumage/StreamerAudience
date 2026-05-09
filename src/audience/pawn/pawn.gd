extends Control
class_name Pawn

signal viewer_changed(viewer_dict: Dictionary)
signal viewer_chatted
signal viewer_soundboard_used(sound_name: String)

var id: int = -1:
	set = set_id
var seat: int = -1:
	set(value):
		seat = value
		_update_audio_bus()
var row: int = -1:
	set(value):
		row = value
		_update_audio_bus()
var customizations: Dictionary[String, Resource] = {}
var _audio_bus_idx: int = -1
var _is_sleeping: bool = false
var _is_audio_bus_update_queued: bool = false
var _breathing_cycle: float = 0.0

@onready var audio_emitter: AudioEmitter = $AudioEmitter
@onready var pawn_head: PawnPart = $PawnHead
@onready var pawn_body: PawnPart = $PawnBody



func _ready() -> void:
	id = get_index()
	_initialize_audio_bus()
	await get_tree().create_timer(randf_range(0.25, 3)).timeout
	audio_emitter.play_sound(AudioEmitter.PlayerType.TWO_DIMEN, "test", 0.0, global_position)


func _process(delta: float) -> void:
	if is_speaking():
		_breathing_cycle = 0.0
		
		pawn_head.set_part_scale(
			Vector2(1 - (_get_linear_speaking_vol() * 0.5), 
					1 + (_get_linear_speaking_vol() * 0.5))
		)
		pawn_body.set_part_scale(
			Vector2(1 - (_get_linear_speaking_vol() * 0.25), 
					1 + (_get_linear_speaking_vol() * 0.5))
		)
	else:
		var sin: float = sin(wrapf(_breathing_cycle, -PI, PI))
		
		pawn_head.set_part_scale(
			Vector2(1 - (0.05 * sin(wrapf(_breathing_cycle, -PI, PI))),
					1 + (0.05 * sin(wrapf(_breathing_cycle, -PI, PI))))
		)
		pawn_head.position = Vector2(0, -15) * (0.1 * sin)
		pawn_body.set_part_scale(
			Vector2(1 - (0.1 * sin(wrapf(_breathing_cycle, -PI, PI))),
					1 + (0.1 * sin(wrapf(_breathing_cycle, -PI, PI))))
		)
		
		_breathing_cycle += delta
		#audio_emitter.play_sound(AudioEmitter.PlayerType.TWO_DIMEN, "test", 0.0, global_position)


func _initialize_audio_bus() -> void:
	_audio_bus_idx = AudioServer.bus_count
	AudioServer.add_bus(_audio_bus_idx)
	AudioServer.set_bus_send(_audio_bus_idx, "PawnsMaster")
	
	var template_idx: int = AudioServer.get_bus_index("PawnAudioTemplate")
	
	for i in AudioServer.get_bus_effect_count(template_idx):
		AudioServer.add_bus_effect(_audio_bus_idx, AudioServer.get_bus_effect(template_idx, i))
	
	_update_audio_bus()


func _update_audio_bus() -> void:
	if not is_node_ready():
		await ready
	
	if _is_audio_bus_update_queued:
		return
	
	_is_audio_bus_update_queued = true
	await get_tree().process_frame
	
	var audio_bus_name: String = ""
	
	if not id == -1:
		audio_bus_name = str("Seat ", seat, ", Row ", row)
		AudioServer.set_bus_name(_audio_bus_idx, audio_bus_name)
	else:
		audio_bus_name = "PawnUnused"
	
	audio_emitter.audio_bus = audio_bus_name
	_is_audio_bus_update_queued = false


func _get_linear_speaking_vol() -> float:
	var vol_left: float = AudioServer.get_bus_peak_volume_left_db(_audio_bus_idx, 0)
	var vol_right: float = AudioServer.get_bus_peak_volume_right_db(_audio_bus_idx, 0)
	
	if vol_left > vol_right:
		return db_to_linear(vol_left)
	
	return db_to_linear(vol_right)



func set_volume(new_vol: float) -> void:
	AudioServer.set_bus_volume_linear(_audio_bus_idx, new_vol)


func set_id(new_id: int) -> void:
	var current_id: int = id
	
	id = new_id
	visible = not id == -1
	set_process(not id == -1)
	
	if not id == current_id:
		_update_audio_bus()
		viewer_changed.emit(id)



func is_speaking() -> bool:
	return audio_emitter.is_playing()
