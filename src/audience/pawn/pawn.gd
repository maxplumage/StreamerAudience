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
		
		if not is_node_ready():
			await ready
		
		soundboard.update_audio_bus()
var row: int = -1:
	set(value):
		row = value
		
		if not is_node_ready():
			await ready
		
		soundboard.update_audio_bus()
var customizations: Dictionary[String, Resource] = {}

var _is_sleeping: bool = false
var _breathing_cycle: float = 0.0

@onready var soundboard: AudioEmitter = $SoundBoard
@onready var pawn_head: PawnPart = $PawnHead
@onready var pawn_body: PawnPart = $PawnBody



func _ready() -> void:
	StreamerBot.chat_message_sent.connect(_on_StreamerBot_chat_message_sent)
	StreamerBot.reward_redeemed.connect(_on_StreamerBot_reward_redeemed)
	_breathing_cycle = randf_range(0, 15)



func _process(delta: float) -> void:
	if is_speaking():
		_breathing_cycle = 0.0
		
		pawn_head.set_part_scale(
			Vector2(1 - (soundboard.get_linear_speaking_vol()* 0.5), 
					1 + (soundboard.get_linear_speaking_vol()* 0.5))
		)
		pawn_head.position = Vector2()
		pawn_body.set_part_scale(
			Vector2(1 - (soundboard.get_linear_speaking_vol()* 0.25), 
					1 + (soundboard.get_linear_speaking_vol()* 0.5))
		)
	else:
		var sin: float = sin(_breathing_cycle)
		
		pawn_head.set_part_scale(Vector2(1 - (0.08 * sin), 1 + (0.05 * sin)))
		pawn_head.position = Vector2(0, -15) * (0.1 * sin)
		pawn_body.set_part_scale(Vector2(1 - (0.1 * sin), 1 + (0.1 * sin)))
		_breathing_cycle += delta


func speak(from_category: String) -> void:
	while soundboard.is_busy():
		await get_tree().process_frame
	
	soundboard.play_sound(AudioEmitter.PlayerType.TWO_DIMEN, from_category, 0.0, global_position)



func set_id(new_id: int) -> void:
	var current_id: int = id
	
	id = new_id
	visible = not id == -1
	set_process(not id == -1)
	
	if not id == current_id:
		var viewer_data: Dictionary = ViewerDatabase.get_viewer_data_by_id(id)
		
		soundboard.update_audio_bus()
		soundboard.load_soundboard(viewer_data.soundboard)
		viewer_changed.emit(id)



func is_speaking() -> bool:
	return soundboard.is_playing()



func _on_StreamerBot_chat_message_sent(user_name: String, user_id: int, message: String, is_first_words: bool) -> void:
	speak("chat")


func _on_StreamerBot_reward_redeemed(user_name: String, user_id: int, reward: String, input: String) -> void:
	match reward:
		_:
			speak(reward.to_lower())
