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
	var renamed := DirAccess.rename_absolute(temp, final)
	if renamed != OK:
		return false
	var mirror := "user://profile_b.json"
	var mirror_file := FileAccess.open(mirror, FileAccess.WRITE)
	if mirror_file == null:
		return true
	mirror_file.store_string(JSON.stringify(profile))
	mirror_file.flush()
	mirror_file.close()
	return true

static func load_profile() -> Dictionary:
	var candidates: Array[Dictionary] = []
	for path in ["user://profile_a.json","user://profile_b.json"]:
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null:
			continue
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		file.close()
		if parsed is Dictionary:
			candidates.append(parsed)
	if candidates.is_empty():
		return {}
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("generation",0)) > int(b.get("generation",0)))
	var latest: Dictionary = candidates[0]
	if !is_valid_profile(latest):
		for candidate in candidates:
			if is_valid_profile(candidate):
				return candidate
		return {}
	return latest

static func is_valid_profile(profile: Dictionary) -> bool:
	if int(profile.get("schema",0)) != 1:
		return false
	if int(profile.get("generation",-1)) < 0:
		return false
	if int(profile.get("wallet",-1)) < 0 or int(profile.get("reputation",-1)) < 0:
		return false
	var build: Variant = profile.get("build", {})
	if build is Dictionary:
		var build_dict: Dictionary = build
		if build_dict.get("case","") != "" and !Catalog.get_def(str(build_dict.get("case",""))):
			return false
	return true

static func migrate_profile(profile: Dictionary) -> Dictionary:
	if int(profile.get("schema", 0)) == 1:
		return profile
	var migrated := profile.duplicate(true)
	migrated.schema = 1
	migrated.generation = int(profile.get("generation", 0))
	migrated.wallet = maxi(int(profile.get("credits", 0)), 0)
	migrated.reputation = maxi(int(profile.get("reputation", 0)), 0)
	migrated.erase("credits")
	return migrated

static func clone_sandbox(profile: Dictionary) -> Dictionary:
	var cloned := profile.duplicate(true)
	cloned.active_job = ""
	cloned.completed_runs = []
	cloned.receipts = []
	cloned.mode = "sandbox"
	return cloned

static func save_settings(settings: Dictionary) -> bool:
	var file := FileAccess.open("user://settings.json", FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(settings))
	file.flush()
	file.close()
	return true

static func load_settings() -> Dictionary:
	var file := FileAccess.open("user://settings.json", FileAccess.READ)
	if file == null:
		return {"ui_scale":100,"mute":false,"reduced_motion":false}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		return parsed
	return {"ui_scale":100,"mute":false,"reduced_motion":false}
