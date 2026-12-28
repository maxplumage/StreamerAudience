extends Node

var _config: ConfigFile = ConfigFile.new()
var _config_save_location: String = "user://streamer_suite.cfg"
var soundboard_dir: String = ""
var streamerbot_websocket_ip: String = ""
var twitch_event_chat_message_freq: float = 1.0
var twitch_event_soundboard_freq: Dictionary[String, Dictionary] = {
			"Scream" = {
				chat_frequency_adjustment = 5,
				sanity_adjustment = -5
			},
			"Complement" = {
				alignment_adjustment = 2
			},
			"Insult" = {
				alignment_adjustment = -2
			},
			"Cheer" = {
				alignment_adjustment = 1
			},
			"Jeer" = {
				alignment_adjustment = -1
			},
			"WHAT" = {
				chat_frequency_adjustment = 3,
				sanity_adjustment = -2
			},
			"Words of Wisdom" = {
				alignment_adjustment = 2,
				sanity_adjustment = 2
			},
			"Words of Insanity" = {
				alignment_adjustment = -2,
				sanity_adjustment = -2
			}
}


func _init() -> void:
	if not _config.load(_config_save_location) == OK:
		print("StreamerSuite: config file not found, creating...")
		
		_config.set_value("IP", "streamerbot_websocket_ip", streamerbot_websocket_ip)
		_config.set_value("Twitch Event", "chat_message_freq", twitch_event_chat_message_freq)
		_config.set_value("Twitch Event", "sound_freq", twitch_event_soundboard_freq)
		_config.set_value("Soundboard", "directory", soundboard_dir)
		_config.save(_config_save_location)
	else:
		print("StreamerSuite: config file found!")
		streamerbot_websocket_ip = _config.get_value("IP", "streamerbot_websocket_ip", "")
		twitch_event_chat_message_freq = _config.get_value("Twitch Event", "chat_message_freq", 1.0)
		twitch_event_soundboard_freq = _config.get_value("Twitch Event", "sound_freq", {})
		soundboard_dir = _config.get_value("Soundboard", "directory", "")
	
	streamerbot_websocket_ip = _config.get_value("IP", "streamerbot_websocket_ip", streamerbot_websocket_ip)
	twitch_event_chat_message_freq = _config.get_value("Twitch Event", "chat_message_freq", twitch_event_chat_message_freq)
	twitch_event_soundboard_freq = _config.get_value("Twitch Event", "sound_freq", twitch_event_soundboard_freq)


func _exit_tree() -> void:
	_config.set_value("IP", "streamerbot_websocket_ip", streamerbot_websocket_ip)
	_config.set_value("Twitch Event", "chat_message_freq", twitch_event_chat_message_freq)
	_config.set_value("Twitch Event", "sound_freq", twitch_event_soundboard_freq)
	_config.set_value("Soundboard", "directory", soundboard_dir)
	_config.save(_config_save_location)


func _ready() -> void:
	StreamerBot.websocket_url = str("ws://", streamerbot_websocket_ip, "/")
