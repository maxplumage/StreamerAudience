@tool
extends MarginContainer
class_name ChatImage

signal load_finished

var _texture_rect: Control = TextureRect.new()
var _material: ShaderMaterial = ShaderMaterial.new()

@export var autostart: bool = true
@export var load_speed: float = 1.0
@export var texture: Texture2D = null:
	set = set_texture
@export var pixel_size: Vector2 = Vector2(0.018, 0.018):
	set = set_pixel_size
#@export var load_chuck: float = 0.1



func _init() -> void:
	add_child(_texture_rect)
	_material.shader = load("uid://xp07fxtrylpf")
	_texture_rect.material = _material
	
	if not Engine.is_editor_hint():
		_material.set_shader_parameter("load_progress", 0.0)


func _ready() -> void:
	set_process(autostart if not Engine.is_editor_hint() else false)


func _process(delta: float) -> void:
	var load_progress: float = _material.get_shader_parameter("load_progress")
	
	load_progress += (delta * load_speed) / 2.0
	load_progress = min(load_progress, 1)
	_material.set_shader_parameter("load_progress", load_progress)
	
	if _texture_rect is GIFPlayer:
		_texture_rect.speed_scale = load_progress
	
	if load_progress >= 1.0:
		load_finished.emit()
		set_process(false)



func start() -> void:
	set_process(true)


func stop() -> void:
	set_process(false)



func set_texture(new_texture: Texture2D) -> void:
	var old_texture_class: String = texture.get_class() if not texture == null else "null"
	texture = new_texture
	
	if not texture == null:
		if not texture.get_class() == old_texture_class:
			_texture_rect.queue_free()
			
			if texture is GIFTexture:
				_texture_rect = GIFPlayer.new()
			else:
				_texture_rect = TextureRect.new()
			
			_texture_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_texture_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
			_texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
			_texture_rect.material = _material
			add_child(_texture_rect)
	
	if texture is GIFTexture:
		_texture_rect.gif = texture.duplicate()
	else:
		_texture_rect.texture = texture


func set_pixel_size(new_size: Vector2) -> void:
	if not is_node_ready():
		await ready
	
	pixel_size = new_size
	_material.set_shader_parameter("size_x", pixel_size.x)
	_material.set_shader_parameter("size_y", pixel_size.y)


func is_loading() -> bool:
	return is_processing()
