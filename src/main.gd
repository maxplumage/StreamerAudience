extends Node

const ViewerScene: PackedScene = preload("uid://dfbl2f24x38c8")

@onready var audience: Audience = $Audience
@onready var camera_2d: Camera2D = $Camera2D
@onready var viewers: Node = $Viewers
@onready var global_soundboard: AudioEmitter = $GlobalSoundboard
@onready var streamer_bot: StreamerBot = $StreamerBot



func _ready() -> void:
	streamer_bot.event_received.connect(_on_StreamerBot_event_received)
	streamer_bot.streamer_bot_id = "StreamerAudience"
	streamer_bot.subscribe_to_event("Twitch", "RewardRedemption", null, "data:reward:title")
	streamer_bot.add_sub_event("Twitch", "RewardRedemption", preload("uid://w1fti5itnb4c"),
				["Cheer", "Jeer", "Complement", "Insult", "Scream", "WHAT?!", 
				"Words of Wisdom", "Words of Insanity", "Random Sound Effect"]
	)
	streamer_bot.add_sub_event("Twitch", "RewardRedemption", preload("uid://cxxfilq2vk4od"), ["Change Chat Sound"])
	streamer_bot.add_sub_event("Twitch", "RewardRedemption", preload("uid://clrg6pcm4ohaj"), ["Change Pawn Color"])
	streamer_bot.add_sub_event("Twitch", "RewardRedemption", preload("uid://dx51off52ctnx"), ["Change Soundboard"])
	streamer_bot.add_sub_event("Twitch", "RewardRedemption", preload("uid://cxxfilq2vk4od"), ["Change Default Chat Sound"])
	streamer_bot.add_sub_event("Twitch", "RewardRedemption", preload("uid://cihn6fd0sacwj"), ["Change Seat"])
	streamer_bot.add_sub_event("Twitch", "RewardRedemption", preload("uid://cifpcgjo0wrjh"), ["Change Seat Initials"])
	streamer_bot.add_sub_event("Twitch", "RewardRedemption", preload("uid://dk3b1sbmtd2i5"), ["Steal Seat"])
	streamer_bot.add_sub_event("Twitch", "RewardRedemption", preload("uid://w2ipnh5fidr2"), ["Send Viewer to Jail"])
	streamer_bot.add_sub_event("Twitch", "RewardRedemption", preload("uid://cyv4rmlm82qvr"), ["Silence Viewer"])
	streamer_bot.add_sub_event("Twitch", "RewardRedemption", preload("uid://cdoa64g4syswc"), ["Fund Jailed Viewer's Release"])
	
	streamer_bot.subscribe_to_event("Twitch", "ChatMessage", preload("uid://e1i8yokjrwlv"))
	streamer_bot.subscribe_to_event("Twitch", "Follow", preload("uid://dfbqdd62ci8f3"))
	streamer_bot.subscribe_to_event("Twitch", "Sub", preload("uid://bs8ekyfqgwmsj"))
	streamer_bot.subscribe_to_event("Twitch", "PredictionLocked", preload("uid://dukffwmxuefc0"))
	streamer_bot.subscribe_to_event("General", "Donation", preload("uid://cctf3gewubdab"))
	streamer_bot.subscribe_to_event("General", "PresentViewers", preload("uid://bcsc37apntcmu"))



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
