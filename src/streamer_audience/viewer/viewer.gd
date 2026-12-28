extends Node2D
class_name Viewer

signal sleep_status_changed(new_status: bool)
signal jailed_status_changed(new_status: bool)

var id: int = -1:
	set = set_id

var is_jailed: bool = false:
	set = _set_is_jailed
var is_sleeping: bool = false: 
	set = _set_is_sleeping

@onready var silence_timer: Timer = $SilenceTimer
@onready var chat_cooldown_timer: Timer = $ChatCooldownTimer
@onready var sleep_timer: Timer = $SleepTimer
@onready var soundboard: Soundboard = $Soundboard



func _ready() -> void:
	silence_timer.timeout.connect(_on_SilenceTimer_timeout)
	chat_cooldown_timer.timeout.connect(_on_ChatCooldownTimer_timeout)
	sleep_timer.timeout.connect(_on_SleepTimer_timeout)
	SoundboardLoader.reloaded.connect(_on_SoundboardLoader_reloaded)


func _set_is_sleeping(value: bool) -> void:
	is_sleeping = value
	sleep_status_changed.emit(value)
	
	if not is_sleeping:
		sleep_timer.start()
	else:
		sleep_timer.stop()


func _set_is_jailed(new_status: bool) -> void:
	is_jailed = new_status
	jailed_status_changed.emit(is_jailed)



func speak(from_category: String) -> void:
	while soundboard.is_busy():
		await get_tree().process_frame
	
	soundboard.play_sound(AudioEmitter.PlayerType.NORMAL, from_category, 0.0, global_position)


func silence(seconds: float) -> void:
	silence_timer.start(silence_timer.wait_time + seconds)


func unsilence() -> void:
	is_jailed = false
	silence_timer.stop()


func load_soundboard(soundboard_dict: Dictionary) -> void:
	soundboard.load_soundboard(soundboard_dict)



func set_id(new_id: int) -> void:
	if not is_node_ready():
		await ready
	
	id = new_id
	soundboard.load_soundboard(ViewerDatabase.viewer_data_get_var(id, "soundboard", {is_default = true, name = ""}))


func set_soundboard_panning(pan: float) -> void:
	soundboard.panning = pan



func get_silenced_time_left() -> float:
	return silence_timer.time_left


func get_soundboard_vol() -> float:
	return soundboard.get_linear_speaking_vol()



func is_speaking() -> bool:
	return soundboard.is_playing()


func is_silenced() -> bool:
	return not silence_timer.is_stopped()



func _on_SilenceTimer_timeout() -> void:
	is_jailed = false


func _on_ChatCooldownTimer_timeout() -> void:
	ViewerDatabase.viewer_data_increment_var(id, "chat_frequency", -0.25)


func _on_SleepTimer_timeout() -> void:
	is_sleeping = true


func _on_SoundboardLoader_reloaded() -> void:
	load_soundboard(ViewerDatabase.viewer_data_get_var(id, "soundboard"))
