extends HTTPRequest

var _client_id: String = "oowmixco1ktkztgkig4rm3qlewbovs"
var _client_secret: String = "9xtgn8afpvzkaorx2a09317rg34uq8"
var _grant_type: String = "client_credentials"
var _access_token: String = ""
var _request_in_progress: bool = true



func _enter_tree() -> void:
	request_completed.connect(_on_request_completed)
	var link: String = "https://id.twitch.tv/oauth2/token"
	var body: String = str(
		"client_id=", _client_id,
		"&client_secret=", _client_secret,
		"&grant_type=", _grant_type
	)
	
	print(error_string(request(link, [], HTTPClient.METHOD_POST, body)))



func get_client_id() -> String:
	return _client_id


func get_access_token() -> String:
	if _request_in_progress:
		await request_completed
	
	return _access_token



func _on_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	var body_dict: Dictionary = JSON.parse_string(body.get_string_from_utf8())
	
	if body_dict.has("access_token"):
		_access_token = body_dict.access_token
	
	_request_in_progress = false
