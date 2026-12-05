extends Node
## Single entry point for persistence (and later networking).
## Uses user:// only and no threads, so it stays Web-export compatible.

const SAVE_DIR := "user://saves"

## Off in tests, so they neither read nor overwrite the player's save.
var enabled := true


func save_data(slot: String, data: Dictionary) -> Error:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var file := FileAccess.open(_slot_path(slot), FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data))
	return OK


func load_data(slot: String) -> Dictionary:
	var path := _slot_path(slot)
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


func has_save(slot: String) -> bool:
	return FileAccess.file_exists(_slot_path(slot))


func _slot_path(slot: String) -> String:
	return "%s/%s.json" % [SAVE_DIR, slot]
