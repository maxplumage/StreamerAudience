extends Node

signal viewer_data_changed(id: int, variable_name: String, new_value)

const VIEWER_DICT_DEFAULT: Dictionary = {
	user_name = "",
	seat_initials = "nil",
	pawn_color = "WHITE",
	soundboard = {
		is_default = true,
		name = ""
	},
	chat_frequency = 0.0,
	alignment = 50.0,
	sanity = 100,
	volume_mod = 1.0,
	messages_sent = 0,
	level = 0
}
var backups_max: int = 4
var backup_frequency: Dictionary = {
	hours = 1,
	minutes = 0
}: set = _set_backup_frequency

var _local_dir: String = "res://database"
var _viewers: Dictionary[int, Dictionary] = {}
var _timer: Timer = Timer.new()



func _init() -> void:
	viewer_data_initiailze(-1, "MystyrEyekhore")
	viewer_data_set_var(-1, "messages_sent", 999)
	viewer_data_set_var(-1, "level", 69)


func _enter_tree() -> void:
	add_child(_timer)



func _save() -> void:
	var database: ConfigFile = ConfigFile.new()
	var db_backups: PackedStringArray = []
	
	if not database.load(_local_dir.path_join("database.ini")) == OK:
		FileAccess.open(_local_dir.path_join("database.ini"), FileAccess.WRITE)
	else:
		for i in range(1, backups_max + 1):
			var file_name: String = str("database_backup_", i, ".ini")
			
			if not FileAccess.file_exists(_local_dir.path_join(file_name)):
				break
			
			db_backups.append(_local_dir.path_join(file_name))
		
		if not db_backups.size() == backups_max:
			db_backups.append(_local_dir.path_join(str("database_backup_", db_backups.size() + 1, ".ini")))
		
		if not db_backups.is_empty():
			for i in range(db_backups.size(), 0, -1):
				var next_backup: String = db_backups.get(i - 1)
				DirAccess.rename_absolute(next_backup, db_backups.get(i))
		
		DirAccess.rename_absolute(_local_dir.path_join("database.ini"), _local_dir.path_join("database_backup_1.ini"))
	
	for id in _viewers:
		for value in _viewers[id]:
			database.set_value(str(id), value, _viewers[id][value])
	
	database.save(_local_dir.path_join("database.ini"))
	print("ViewerDatabase: database saved successfully.")


func _load() -> void:
	var database: ConfigFile = ConfigFile.new()
	
	if not database.load(_local_dir.path_join("database.ini")) == OK:
		var backup_loaded_successfully: bool = false
		print("ViewerDatabase: main file failed to load, attempting to load backups...")
		
		for i in range(1, backups_max + 1):
			if database.load(_local_dir.path_join(str("database_backup_", i, ".ini"))) == OK:
				backup_loaded_successfully = true
				print(str("Viewerdatabase: database backup ", i, " loaded."))
				break
		
		if not backup_loaded_successfully:
			printerr("ViewerDatabase: backups failed to load, aborting load...")
			return
	
	for viewer in database.get_sections():
		_viewers[int(viewer)] = {}
		
		for stat in database.get_section_keys(viewer):
			_viewers[int(viewer)][stat] = database.get_value(viewer, stat)
	
	print("ViewerDatabase: database loaded successfully.")



func _set_backup_frequency(new_dict: Dictionary) -> void:
	backup_frequency = new_dict
	_timer.wait_time = (3600 * backup_frequency.hours) + (60 * backup_frequency.minutes)



func viewer_data_initiailze(id: int, user_name: String) -> void:
	if has_viewer(id):
		print("StreamerBot: viewer data with id ", id, "already exists, aborting initializtion...")
		return
	
	var new_dict: Dictionary = VIEWER_DICT_DEFAULT.duplicate(true)
	new_dict.user_name = user_name
	new_dict.seat_initials = user_name.left(3)
	_viewers[id] = new_dict



func viewer_data_increment_var(id: int, variable_name: String, by: float, min: float = 0, max: float = 100.0) -> void:
	if not has_viewer(id):
		return
	
	var value = viewer_data_get_var(id, variable_name)
	var target_var_type: int = typeof(value)
	
	if not target_var_type == TYPE_INT and not target_var_type == TYPE_FLOAT:
		print("StreamerBot: attempted to increment value of type ", target_var_type, 
				" from variable ", variable_name, " in dict of id ", id, ".")
		return
	
	value = viewer_data_get_var(id, variable_name)
	value = clamp(value + by, min, max)
	viewer_data_set_var(id, variable_name, value)


func viewer_data_set_var(id: int, variable_name: String, value) -> void:
	if not has_viewer(id):
		return
	
	if not _viewers[id].has(variable_name):
		return
	
	_viewers[id][variable_name] = value
	viewer_data_changed.emit(id, variable_name, value)



func viewer_data_get_var(id: int, variable_name: String, default = null):
	if not has_viewer(id):
		return default
	
	return _viewers[id].get(variable_name, default)


func viewer_data_get_dict_copy(id: int) -> Dictionary:
	if not has_viewer(id):
		print("ViewerDatabase: viewer data with id %s not found, returning empty..." % [id])
		return {}
	
	return _viewers[id].duplicate(true)



func has_viewer(id: int) -> bool:
	return _viewers.has(id)
