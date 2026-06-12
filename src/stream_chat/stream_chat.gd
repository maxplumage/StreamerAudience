extends Window

const ChatMessage: PackedScene = preload("uid://detap7lrmapm1")
const ChatNotification: PackedScene = preload("uid://c5pfoa6ag2otd")

var _queue: Array = []
var _is_processing_queue: bool = false

@onready var streamer_bot: StreamerBot = $StreamerBot
@onready var emote_cache: HTTPImageCache = $EmoteCache
@onready var profile_picture_cache: HTTPImageCache = $ProfilePictureCache
@onready var chat_scroll_container: ScrollContainer = $ChatPanel/ChatScrollContainer
@onready var chat_container: VBoxContainer = $ChatPanel/ChatScrollContainer/ChatContainer



func _ready() -> void:
	streamer_bot.event_received.connect(_on_StreamerBot_event_received)
	streamer_bot.streamer_bot_id = "StreamChat"
	streamer_bot.subscribe_to_event("Twitch", "ChatMessage", preload("uid://c8sp2fgdnj4lw"))
	streamer_bot.subscribe_to_event("Twitch", "RewardRedemptionUpdated", preload("uid://ckx3b4sxmtstj"))
	streamer_bot.subscribe_to_event("Twitch", "Follow", null)
	streamer_bot.subscribe_to_event("Twitch", "Sub", null)
	chat_container.child_order_changed.connect(_on_ChatContainer_child_order_changed)
	set_process(false)


func _process(delta: float) -> void:
	chat_scroll_container.ensure_control_visible(chat_container.get_child(-1))


func _process_queue() -> void:
	if _is_processing_queue:
		return
	
	_is_processing_queue = true
	set_process(true)
	
	while not _queue.is_empty():
		var message_box: Control = _queue.pop_front()
		chat_container.add_child(message_box)
		await message_box.load_finished
		await get_tree().create_timer(0.22 - (min(0.2, _queue.size() * 0.02))).timeout
	
	_is_processing_queue = false
	set_process(false)



func add_to_queue(control: Control) -> void:
	_queue.append(control)
	
	if not _is_processing_queue:
		_process_queue()


func create_chat_message() -> Control:
	return ChatMessage.instantiate()


func create_chat_notification() -> ChatText:
	return ChatNotification.instantiate()


func request_emote(link: String) -> Texture2D:
	return await emote_cache.request_image(link)


func request_profile_picture(id: String) -> Texture2D:
	return await profile_picture_cache.request_image_authorization(
		str("https://api.twitch.tv/helix/users?id=", id),
		await TwitchApi.get_access_token(),
		TwitchApi.get_client_id()
	)



func _on_StreamerBot_event_received(event: EventHandler) -> void:
	event.root = self
	event.streamer_bot = streamer_bot
	event.handle_event()


func _on_ChatContainer_child_order_changed() -> void:
	for i in chat_container.get_children():
		if i.global_position.y < chat_scroll_container.global_position.y:
			i.queue_free()
