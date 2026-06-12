extends Label
class_name ChatText

signal load_finished

const ChatImage: GDScript = preload("uid://nstc2h7rpcgw")
const EMOTE_HEIGHT: int = 24

var _font: Font = label_settings.font if label_settings else get_theme_font("font")
var _font_size: int = label_settings.font_size if label_settings else get_theme_font_size("font_size")
var _emote_positions: Array[int] = []
var _emote_counter: int = 0
var _current_line: int = 1
var _space_size: Vector2 = Vector2()
var _previous_length: int = 0
var _is_text_initialized: bool = false

@export var autostart: bool = true
@export var emote_images: Array[Texture2D] = []
@export var emote_spacing: int = 2
@export var emote_offset: Vector2 = Vector2()

@onready var _line_spacing: float = label_settings.line_spacing if label_settings else get_theme_constant("line_spacing")



func _init() -> void:
	visible_ratio = 0.0


func _ready() -> void:
	_space_size = get_string_size(" ") + Vector2(0, _line_spacing)
	set_process(autostart)
	text = text


func _set(property: StringName, value: Variant) -> bool:
	if property == "text":
		if _is_text_initialized:
			text = value
			return true
		
		if is_node_ready():
			for i in get_children():
				i.queue_free()
			
			_emote_positions.clear()
			_emote_counter = 0
			_current_line = 1
			visible_ratio = 0.0
		
		var img_pos: int = value.find("[img]")
		
		while not img_pos == -1:
			var img_end: int = value.find("]", img_pos)
			
			_emote_positions.append(img_pos)
			value = value.erase(img_pos, img_end - img_pos + 1)
			value = value.insert(img_pos, " ")
			img_pos = value.find("[img]")
		
		_is_text_initialized = true
		text = value
		return true
	
	return false


func _process(delta: float) -> void:
	if not get_line_count() == _current_line:
		var dash_checks: Array[bool] = [
			text[visible_characters - 1].is_valid_float(),
			text[visible_characters - 1] == "_",
			text[visible_characters - 2] == " ",
			visible_ratio >= 1.0,
			not text[visible_characters - 1].is_valid_ascii_identifier(),
		]
		
		if not true in dash_checks:
			_insert_text(visible_characters - 1, "-")
		
		_current_line = get_line_count()
		_previous_length = visible_characters
	
	if visible_characters >= get_current_insert_pos():
		var char_bounds: Rect2 = get_character_bounds(get_current_insert_pos())
		var image_position: Vector2 = char_bounds.position + emote_offset
		var image_size: Vector2 = get_current_image().get_size()
		var image_oversize_calc: float = 0.0
		var image_position_final: Vector2 = Vector2()
		
		image_size *= EMOTE_HEIGHT / image_size.y
		image_oversize_calc = image_size.x / _space_size.x
		image_position_final.x = image_position.x + (image_oversize_calc / 2)
		image_position_final.y = image_position.y
		
		if image_position_final.x + image_size.x > get_rect().size.x:
			_insert_text(get_current_insert_pos(), "\n")
			return
		
		for i in floorf(image_oversize_calc):
			if not _current_line == get_line_count():
				break
			
			_insert_text(get_current_insert_pos(), " ")
		
		if image_position_final.y + image_size.y > get_rect().size.y:
			custom_minimum_size.y = _current_line * EMOTE_HEIGHT
		
		var new_image: ChatImage = ChatImage.new()
		
		new_image.texture = get_current_image()
		new_image.size = image_size
		new_image.pixel_size = Vector2(0.05, 0.05)
		new_image.load_speed = randf_range(0.33, 3.0)
		new_image.position = image_position_final
		add_child(new_image)
		_emote_counter += 1
	
	if visible_ratio >= 1.0:
		load_finished.emit()
		set_process(false)
	
	visible_characters += 1



func _insert_text(at: int, insert_text: String) -> void:
	_shift_inserts(insert_text.length(), _emote_counter)
	#visible_characters += insert_text.length()
	text = text.insert(at, insert_text)


func _remove_text(at: int, count: int) -> void:
	_shift_inserts(-abs(count), _emote_counter)
	text = text.erase(at, count)


func _shift_inserts(by: int, start_index: int) -> void:
	for i in range(start_index, _emote_positions.size()):
		_emote_positions[i] += by



func start() -> void:
	set_process(true)


func stop() -> void:
	set_process(false)


func restart_text() -> void:
	_is_text_initialized = false
	text = text


func is_loading() -> bool:
	return is_processing()


func get_current_insert_pos() -> int:
	if is_counter_out_of_bounds():
		return 999999999999
	
	return _emote_positions[_emote_counter]


func get_current_image() -> Texture2D:
	if is_counter_out_of_bounds():
		return null
	
	return emote_images[_emote_counter]


func get_string_size(string: String) -> Vector2:
	return _font.get_multiline_string_size(string, horizontal_alignment, size.x,
			 _font_size, get_line_count(), autowrap_trim_flags, justification_flags)



func is_counter_out_of_bounds() -> bool:
	if _emote_counter >= _emote_positions.size():
		return true
	
	if _emote_counter >= emote_images.size():
		return true
	
	return false
