class_name SaveManager
extends RefCounted
## Slots de save em user://save_N.json. Slot vazio = dicionario vazio.

const SLOT_COUNT := 3
const PATH := "user://save_%d.json"


static func read_slot(i: int) -> Dictionary:
	var path := PATH % i
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}


static func write_slot(i: int, data: Dictionary) -> void:
	var f := FileAccess.open(PATH % i, FileAccess.WRITE)
	if f == null:
		push_warning("SaveManager: nao abriu slot %d (erro %d)" % [i, FileAccess.get_open_error()])
		return
	f.store_string(JSON.stringify(data))


static func delete_slot(i: int) -> void:
	if FileAccess.file_exists(PATH % i):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH % i))


static func is_empty(i: int) -> bool:
	return read_slot(i).is_empty()
