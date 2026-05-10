extends Node

const VIEWER_DICT_DEFAULT: Dictionary = {
	user_name = "",
	pawn_color = Color(),
	soundboard = {
		is_default = true,
		name = ""
	},
	chat_frequency = 0.0,
	alignment = 50.0,
	sanity = 100,
	volume_mod = 1.0,
}
var backups_max: int = 4
var backup_frequency: Dictionary = {
	hours = 1,
	minutes = 0
}: set = _set_backup_frequency

var _local_dir: String = "res://database"
var _viewers: Dictionary[int, Dictionary] = {}
var _timer: Timer = Timer.new()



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



func get_viewer_data_by_id(id: int) -> Dictionary:
	if not _viewers.has(id):
		print("ViewerDatabase: viewer data with id %s not found, returning empty..." % [id])
		return {}
	
	return _viewers.get(id)
