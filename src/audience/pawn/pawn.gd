extends Control
class_name Pawn

var viewer: Viewer = null:
	set = set_viewer
var customizations: Dictionary[String, Resource] = {}

var _is_sleeping: bool = false
var _breathing_cycle: float = 0.0

@onready var pawn_head: PawnPart = $PawnHead
@onready var pawn_body: PawnPart = $PawnBody
@onready var sleep_timer: Timer = $SleepTimer



func _ready() -> void:
	StreamerBot.chat_message_sent.connect(_on_StreamerBot_chat_message_sent)
	StreamerBot.reward_redeemed.connect(_on_StreamerBot_reward_redeemed)
	sleep_timer.timeout.connect(_on_sleep_timer_timeout)
	_breathing_cycle = randf_range(0, 15)
	set_process(false)



func _process(delta: float) -> void:
	if viewer.is_speaking():
		_breathing_cycle = 0.0
		
		pawn_head.set_part_scale(
			Vector2(1 - (viewer.get_soundboard_vol() * 0.5), 
					1 + (viewer.get_soundboard_vol() * 0.5))
		)
		pawn_head.position = Vector2()
		pawn_body.set_part_scale(
			Vector2(1 - (viewer.get_soundboard_vol() * 0.25), 
					1 + (viewer.get_soundboard_vol() * 0.5))
		)
	else:
		var sin: float = sin(_breathing_cycle)
		var increment: float = delta
		
		pawn_head.set_part_scale(Vector2(1 - (0.08 * sin), 1 + (0.05 * sin)))
		pawn_head.position = Vector2(0, -15) * (0.1 * sin)
		pawn_body.set_part_scale(Vector2(1 - (0.1 * sin), 1 + (0.1 * sin)))
		
		if _is_sleeping:
			increment *= 0.5
		
		_breathing_cycle += increment



func set_viewer(new_viewer: Viewer) -> void:
	if viewer == new_viewer:
		return
	
	viewer = new_viewer
	pawn_head.visible = not viewer == null
	pawn_body.visible = not viewer == null
	set_process(not viewer == null)
	
	if not viewer == null:
		var pawn_color: Color = Color(ViewerDatabase.viewer_data_get_var(viewer.id, "pawn_color", "WHITE"))
		pawn_body.color = pawn_color
		pawn_head.color = pawn_color
		sleep_timer.start()
	else:
		sleep_timer.stop()



func _on_StreamerBot_chat_message_sent(user_name: String, user_id: int, message: String, is_first_words: bool) -> void:
	if not viewer:
		return
	
	if not user_id == viewer.id:
		return
	
	sleep_timer.start()
	_is_sleeping = false


func _on_StreamerBot_reward_redeemed(user_name: String, user_id: int, reward: String, input: String) -> void:
	if not viewer:
		return
	
	if not user_id == viewer.id:
		return
	
	match reward:
		"Change Pawn Color":
			if Color.html_is_valid(input):
				var html_color: Color = Color(input, 1.0)
				
				pawn_body.color = html_color
				pawn_head.color = html_color
				ViewerDatabase.viewer_data_set_var(viewer.id, "pawn_color", input)
				return
			
			StreamerBot.refund_reward("not a valid HTML color code.")
	
	_is_sleeping = false
	sleep_timer.start()




func _on_sleep_timer_timeout() -> void:
	_is_sleeping = true
