extends HTTPRequest
class_name HTTPImageCache

var _buffer: PackedByteArray = []
var _cache: Dictionary[String, Dictionary] = {}
var _last_request_file_type: String = ""
var _last_request_success: bool = false
var _is_handling_nested_link: bool = false

@export var cache_path: String = "default" 
@export var nested_link_index: String = ""
@export var trim_dead_space: bool = false



func _ready() -> void:
	if not DirAccess.dir_exists_absolute(_get_cache_path()):
		DirAccess.make_dir_recursive_absolute(_get_cache_path())
	
	for i in DirAccess.get_files_at(_get_cache_path()):
		_cache[i.get_basename()] = {
			texture = null,
			type = i.get_extension(),
		}
	
	request_completed.connect(_on_request_completed)



func _handle_successful_image_request(link: String) -> Texture2D:
	var link_readable: String = _get_readable_link(link)
	var link_path: String = _get_readable_link_path(link)
	
	var new_dict: Dictionary = {
		texture = null,
		type = _last_request_file_type
	}
	
	match _last_request_file_type:
		var type when type.matchn("gif"):
			new_dict.texture = GIFTexture.load_from_buffer(_buffer)
		_:
			var new_image: Image = Image.new()
			new_image.load_png_from_buffer(_buffer)
			
			if trim_dead_space:
				for i in 2:
					var crop: Vector2 = Vector2(INF, INF)
					
					for y in new_image.get_height():
						for x in new_image.get_width():
							if new_image.get_pixel(x, y).a <= 0.15:
								continue
							
							if crop.y == INF:
								crop.y = y
							
							if crop.x == 0:
								break
							
							if x < crop.x:
								crop.x = x
						
						if crop == Vector2():
							break
					
					new_image.rotate_180()
					new_image.crop(new_image.get_width() - crop.x, new_image.get_height() - crop.y)
				
				_buffer = new_image.save_png_to_buffer()
			
			new_dict.texture = ImageTexture.new()
			new_dict.texture.set_image(new_image)
	
	var file: FileAccess = FileAccess.open(str(link_path, ".", _last_request_file_type), FileAccess.WRITE)
	file.store_buffer(_buffer)
	file.close()
	
	_cache[link_readable] = new_dict
	_buffer.clear()
	return _cache[link_readable].texture


func _get_readable_link(link: String) -> String:
	return link.replace("/", "_")


func _get_readable_link_path(link: String) -> String:
	return _get_cache_path().path_join(_get_readable_link(link))


func _get_cache_path() -> String:
	return OS.get_user_data_dir().path_join(cache_path)


func _get_image_from_cache(link: String) -> Texture2D:
	var link_readable: String = _get_readable_link(link)
	var link_path: String = _get_readable_link_path(link)
	
	if _cache.has(link_readable):
		var cached_image: Texture2D =  _cache[link_readable].texture
		var link_path_with_extension: String = str(link_path, ".", _cache[link_readable].type)
		
		if cached_image == null:
			match _cache[link_readable].type:
				var type when type.matchn("gif"):
					cached_image = GIFTexture.load_from_file(link_path_with_extension)
				_:
					cached_image = ImageTexture.new()
					cached_image.set_image(Image.load_from_file(link_path_with_extension))
			
			_cache[link_readable].texture = cached_image
		
		return cached_image
	
	return null



func request_image_authorization(link: String, token: String, client_id: String) -> Texture2D:
	var cached_image: Texture2D = _get_image_from_cache(link)
	
	if not cached_image == null:
		return cached_image
	
	var err: Error = request(link, [str("Authorization: Bearer ", token), str("Client-Id: ", client_id)])
	
	if not err == OK:
		push_error("HTTPImageCache: could not connect to ", link, ", returned ", err, ".")
		return null
	
	await request_completed
	
	if _is_handling_nested_link:
		await request_completed
	
	if _last_request_success:
		return _handle_successful_image_request(link)
	
	return null


func request_image(link: String) -> Texture2D:
	var cached_image: Texture2D = _get_image_from_cache(link)
	
	if not cached_image == null:
		return cached_image
	
	var err: Error = request(link)
	
	if not err == OK:
		push_error("HTTPImageCache: could not connect to ", link, ", returned ", err, ".")
		return null
	
	await request_completed
	
	if _is_handling_nested_link:
		await request_completed
	
	if _last_request_success:
		return _handle_successful_image_request(link)
	
	return null







func _on_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	print("HTTPImageCache: http image request completed with result ", result, ", response code ", response_code, ".")
	
	if response_code == 200:
		if not nested_link_index.is_empty() and not _is_handling_nested_link:
			var body_dict: Dictionary = JSON.parse_string(body.get_string_from_utf8()).data[0]
			var nested_link: String = JILibrary.get_nested_value_from_dictionary(body_dict, nested_link_index, "")
			
			if not nested_link.is_empty():
				_is_handling_nested_link = true
				request(nested_link)
				return
			else:
				result = RESULT_REQUEST_FAILED
	else:
		result == RESULT_REQUEST_FAILED
	
	if result == RESULT_SUCCESS:
		for i in headers:
			if i.begins_with("Content-Type"):
				_last_request_file_type = i.get_slice("/", 1)
				break
	
	_buffer = body
	_is_handling_nested_link = false
	_last_request_success = result == OK
