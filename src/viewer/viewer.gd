extends Node2D
class_name Viewer

var id: int = -1:
	set = set_id
var pawn: Pawn = null: 
	set = set_pawn

var is_jailed: bool = false

@onready var silence_timer: Timer = $SilenceTimer
@onready var chat_cooldown_timer: Timer = $ChatCooldownTimer
@onready var soundboard: AudioEmitter = $Soundboard



func _ready() -> void:
	silence_timer.timeout.connect(_on_SilenceTimer_timeout)
	chat_cooldown_timer.timeout.connect(_on_ChatCooldownTimer_timeout)
	StreamerBot.chat_message_sent.connect(_on_StreamerBot_chat_message_sent)
	StreamerBot.reward_redeemed.connect(_on_StreamerBot_reward_redeemed)



func speak(from_category: String) -> void:
	while soundboard.is_busy():
		await get_tree().process_frame
	
	soundboard.play_sound(AudioEmitter.PlayerType.TWO_DIMEN, from_category, 0.0, global_position)


func silence(seconds: float) -> void:
	silence_timer.start(silence_timer.wait_time + seconds)



func set_id(new_id: int) -> void:
	if not is_node_ready():
		await ready
	
	id = new_id
	soundboard.load_soundboard(ViewerDatabase.viewer_data_get_var(id, "soundboard", {is_default = true, name = ""}))


func set_pawn(new_pawn: Pawn) -> void:
	pawn = new_pawn
	return



func get_soundboard_vol() -> float:
	return soundboard.get_linear_speaking_vol()


func is_speaking() -> bool:
	return soundboard.is_playing()



func _on_SilenceTimer_timeout() -> void:
	is_jailed = false


func _on_ChatCooldownTimer_timeout() -> void:
	ViewerDatabase.viewer_data_increment_var(id, "chat_frequency", -0.25)


func _on_StreamerBot_chat_message_sent(user_name: String, user_id: int, message: String, is_first_words: bool) -> void:
	if not user_id == id:
		return
	
	if not silence_timer.is_stopped():
		if is_jailed:
			speak("silenced" if not is_jailed else "jailed")
		
		ViewerDatabase.viewer_data_increment_var(user_id, "chat_frequency", 0.5)
		return
	
	speak("chat")
	ViewerDatabase.viewer_data_increment_var(user_id, "chat_frequency", 1.0)


func _on_StreamerBot_reward_redeemed(user_name: String, user_id: int, reward: String, input: String) -> void:
	if not user_id == id:
		return
	
	match reward:
		"Change Chat Sound":
			var soundboard: Dictionary = ViewerDatabase.viewer_data_get_var(user_id, "soundboard")
			
			if not soundboard.is_default:
				StreamerBot.refund_reward("you cannot use a custom chat sound with a custom soundboard.")
				return
			
			if not SoundboardLoader.has_default_chat_sound(input):
				StreamerBot.refund_reward("chat sound ", input, " not found.")
				return
			
			soundboard.name = input
			ViewerDatabase.viewer_data_set_var(user_id, "soundboard", soundboard)
		"Change Soundboard":
			var soundboard: Dictionary = ViewerDatabase.viewer_data_get_var(user_id, "soundboard")
			
			if not SoundboardLoader.has_soundboard(input):
				StreamerBot.refund_reward(str("soundboard ", input, " not found."))
				return
			
			soundboard.name = input
			ViewerDatabase.viewer_data_set_var(user_id, "soundboard", soundboard)
		_ when not reward.begins_with("Change") and not reward == "Silence Viewer" and not reward == "Send Viewer to Jail":
			if not silence_timer.is_stopped():
				StreamerBot.refund_reward(str("you are silenced for ", 
							int(silence_timer.time_left), " seconds!"))
				return
			
			speak(reward.to_lower())
			ViewerDatabase.viewer_data_increment_var(id, "chat_frequency", 2.0)
