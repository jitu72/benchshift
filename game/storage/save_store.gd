class_name SaveStore
extends RefCounted

static func save_profile(profile: Dictionary) -> bool:
	var dir := DirAccess.open("user://")
	if dir == null:
		DirAccess.make_dir_absolute("user://")
	var temp := "user://profile_a.tmp"
	var final := "user://profile_a.json"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(profile))
	file.flush()
	file.close()
	var check := FileAccess.open(temp, FileAccess.READ)
	if check == null:
		return false
	check.close()
	return DirAccess.rename_absolute(temp, final) == OK

static func load_profile() -> Dictionary:
	var file := FileAccess.open("user://profile_a.json", FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	return parsed if parsed is Dictionary else {}
