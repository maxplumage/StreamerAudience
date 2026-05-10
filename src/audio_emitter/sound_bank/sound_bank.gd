@tool
class_name SoundBank
extends Resource

"""
A resource for storing sounds into catagories that can be played by AudioEmitter.

Catagories are formatted as such:
	{
		category_name = AudioStreamRandomizer
	}

Place sounds in AudioStreamRandomizer.
"""

enum AddType {SINGLE, DIR}

@export_storage var _categories: Dictionary[String, SoundBankCategory] = {}
var _add_type: AddType = AddType.SINGLE
var _add_category_callable: Callable = add_category
var _remove_category_callable: Callable = remove_category
var _new_category_name: String = ""
var _category_to_remove: String = ""



func add_category(category_name: String) -> void:
	if _categories.has(category_name):
		print(resource_path.get_file(), ": category with name ", category_name, " already exists.")
		return
	
	_categories[category_name] = SoundBankCategory.new()
	notify_property_list_changed()


func remove_category(category_name: String) -> void:
	_categories.erase(category_name)
	_category_to_remove = ""
	notify_property_list_changed()


func add_sound_to_category(category_name: String, sound: AudioStream) -> void:
	var category: SoundBankCategory = get_category(category_name)
	
	if not category:
		return
	
	category.sounds.append(sound)
	notify_property_list_changed()



func get_category(category_name: String) -> SoundBankCategory:
	return _categories.get(category_name)



func _set(property: StringName, value: Variant) -> bool:
	if property.begins_with("_category_add-"):
		if property.ends_with("new_category_name"):
			_new_category_name = value
			return true
		
		if property.ends_with("add_category"):
			_add_category_callable = value
			return true
	
	if property.begins_with("_category_remove-"):
		if property.ends_with("category_to_remove"):
			_category_to_remove = value
			return true
		
		if property.ends_with("remove_category"):
			_remove_category_callable = value
			return true
	
	if property.begins_with("sbc_"):
		var split: PackedStringArray = property.split("-")
		var category_name: String = split[0].trim_prefix("sbc_")
		var sound_property: String = split[1]
		
		if sound_property.matchn("add_type"):
			_add_type = value
			notify_property_list_changed()
			return true
		
		if sound_property.matchn("add_sound"):
			if not _categories[category_name].has_sound(value):
				_categories[category_name].sounds.append(value)
			
			notify_property_list_changed()
			return true
		
		if sound_property.matchn("add_dir"):
			var dir: DirAccess = DirAccess.open(value)
			
			if dir:
				dir.list_dir_begin()
				
				var file: String = dir.get_next()
				var files_to_add: PackedStringArray = []
				var extensions_to_add: PackedStringArray = ["ogg", "wav", "mp3"]
				
				while not file.is_empty():
					if file.get_extension() in extensions_to_add:
						files_to_add.append(file)
					
					file = dir.get_next()
				
				for i in files_to_add:
					var audio_stream: AudioStream = load(dir.get_current_dir().path_join(i))
					
					if not _categories[category_name].has_sound(audio_stream):
						_categories[category_name].sounds.append(audio_stream)
			
			
			notify_property_list_changed()
			return true
		
		if sound_property.matchn("sounds"):
			_categories[category_name].sounds = value
			notify_property_list_changed()
			return true
	
	return false


func _get(property: StringName) -> Variant:
	if property.begins_with("_category_add-"):
		if property.ends_with("new_category_name"):
			return _new_category_name
		
		if property.ends_with("add_category"):
			return _add_category_callable.bind(_new_category_name)
	
	if property.begins_with("_category_remove-"):
		if property.ends_with("category_to_remove"):
			return _category_to_remove
		
		if property.ends_with("remove_category"):
			return _remove_category_callable.bind(_category_to_remove)
	
	if property.begins_with("sbc_"):
		var split: PackedStringArray = property.split("-")
		var category_name: String = split[0].trim_prefix("sbc_")
		var sound_property: String = split[1]
		
		if sound_property.matchn("add_type"):
			return _add_type
		
		# Functionally does nothing, but makes the field empty instead of "<null>"
		# for asthetic purposes.
		if sound_property.matchn("add_dir"):
			return ""
		
		if sound_property.matchn("sounds"):
			return _categories[category_name].sounds
	
	return


#func _property_can_revert(property: StringName) -> bool:
	#if 


func _get_property_list() -> Array[Dictionary]:
	var property_list: Array[Dictionary] = []
	
	property_list.append({
		name = "Global Settings",
		type = TYPE_NIL,
		usage = PROPERTY_USAGE_GROUP
	})
	
	property_list.append({
		name = "Add Category",
		type = TYPE_NIL,
		usage = PROPERTY_USAGE_SUBGROUP,
		hint_string = "_category_add-"
	})
	
	property_list.append({
		name = "_category_add-new_category_name",
		type = TYPE_STRING
	})
	
	property_list.append({
		name = "_category_add-add_category",
		type = TYPE_CALLABLE,
		usage = PROPERTY_USAGE_EDITOR,
		hint = PROPERTY_HINT_TOOL_BUTTON,
		hint_string = "Add Category"
	})
	
	property_list.append({
		name = "Remove Category",
		type = TYPE_NIL,
		usage = PROPERTY_USAGE_SUBGROUP,
		hint_string = "_category_remove-"
	})
	
	property_list.append({
		name = "_category_remove-category_to_remove",
		type = TYPE_STRING,
		hint = PROPERTY_HINT_ENUM,
		hint_string = ",".join(_categories.keys())
	})
	
	property_list.append({
		name = "_category_remove-remove_category",
		type = TYPE_CALLABLE,
		usage = PROPERTY_USAGE_EDITOR,
		hint = PROPERTY_HINT_TOOL_BUTTON,
		hint_string = "Remove Category"
	})
	
	property_list.append({
		name = "Sound Bank Categories",
		type = TYPE_NIL,
		usage = PROPERTY_USAGE_GROUP,
	})
	
	for i: String in _categories:
		property_list.append({
			name = i,
			type = TYPE_NIL,
			usage = PROPERTY_USAGE_SUBGROUP,
			hint_string = str("sbc_", i, "-")
		})
		
		property_list.append({
			name = str("sbc_", i, "-add_type"),
			type = TYPE_INT,
			hint = PROPERTY_HINT_ENUM,
			hint_string = JILibrary.convert_enum_keys_to_string(AddType)
		})
		
		match _add_type:
			AddType.SINGLE:
				property_list.append({
					name = str("sbc_", i, "-add_sound"),
					type = TYPE_OBJECT,
					hint = PROPERTY_HINT_RESOURCE_TYPE,
					hint_string = "AudioStream"
				})
			AddType.DIR:
				property_list.append({
					name = str("sbc_", i, "-add_dir"),
					type = TYPE_STRING,
					hint = PROPERTY_HINT_DIR,
				})
		
		property_list.append({
			name = str("sbc_", i, "-sounds"),
			type = TYPE_ARRAY,
		})
	
	return property_list
