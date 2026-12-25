class_name AssemblyRules
extends RefCounted

static func preview_install(build: Dictionary, uid: String, host_uid: String, anchor_id: String) -> Dictionary:
	if build.get("mains", false) or build.get("power","off") == "on":
		return {"success":false,"reason":"POWERED_ON","related":[]}
	if build.get("panel_closed", true):
		return {"success":false,"reason":"PANEL_CLOSED","related":["panel"]}

	var def: Dictionary = Catalog.get_def(uid)
	if def.is_empty():
		return {"success":false,"reason":"UNKNOWN_PART","related":[uid]}
	var category := str(def.get("category",""))

	if category == "ram":
		if host_uid != "mb1":
			return {"success":false,"reason":"HOST_INVALID","related":["mb1"]}
		var board_def: Dictionary = Catalog.get_def(build.get("board",""))
		if str(def.get("generation","")) != str(board_def.get("memory","")):
			return {"success":false,"reason":"GENERATION_MISMATCH","related":[board_def.id]}
		var gb := 0
		for ram_id in build.get("ram", []):
			gb += int(Catalog.get_def(ram_id).get("capacity",0))
		if gb + int(def.get("capacity",0)) > 32:
			return {"success":false,"reason":"MEMORY_CAPACITY","related":["board"]}
		var occupied: Array = build.get("ram", [])
		if anchor_id == "A2" and occupied.size() >= 2:
			return {"success":false,"reason":"SLOT_OCCUPIED","related":["A2"]}
		return {"success":true,"reason":"","related":[anchor_id]}

	if category == "gpu":
		var case_def: Dictionary = Catalog.get_def(build.get("case",""))
		var length := int(def.get("length",0))
		var clearance := int(case_def.get("gpu_mm",0))
		if length > clearance:
			return {
				"success":false,"reason":"FIT_LENGTH",
				"related":[str(length - clearance)],
				"message":"%s is %d mm too long for %s." % [def.label, length - clearance, case_def.label]
			}
		if build.get("gpu","") != "":
			return {"success":false,"reason":"EXPANSION_OCCUPIED","related":["x16"]}
		return {"success":true,"reason":"","related":["x16"]}

	if category == "cooler":
		var case_def: Dictionary = Catalog.get_def(build.get("case",""))
		var height := int(def.get("height",0))
		if height > int(case_def.get("cooler_mm",0)):
			return {"success":false,"reason":"FIT_HEIGHT","related":[str(height - int(case_def.cooler_mm))]}
		return {"success":true,"reason":"","related":["cpu"]}

	if category == "psu":
		if build.get("psu","") != "":
			return {"success":false,"reason":"PSU_OCCUPIED","related":["psu"]}
		return {"success":true,"reason":"","related":["psu"]}

	if category == "storage":
		if str(def.get("kind","")) == "M2" and build.get("m2","") != "":
			return {"success":false,"reason":"M2_OCCUPIED","related":["m2"]}
		if str(def.get("kind","")) == "SATA" and build.get("storage","").size() >= 1:
			return {"success":false,"reason":"SATA_OCCUPIED","related":["sata"]}
		return {"success":true,"reason":"","related":["storage"]}

	return {"success":true,"reason":"","related":[anchor_id]}

static func preview_remove(build: Dictionary, uid: String) -> Dictionary:
	if build.get("mains", false) or build.get("power","off") == "on":
		return {"success":false,"reason":"MAINS_CONNECTED","related":["mains"]}
	if build.get("gpu_lead_connected", false) and build.get("gpu","") == uid:
		return {"success":false,"reason":"HAS_CHILD","related":["gpu.pwr1"]}
	if uid.begins_with("cpu") or uid == "cpu":
		if build.get("cooler","") != "":
			return {"success":false,"reason":"HAS_CHILD","related":[build.cooler]}
	if build.get("board","") == uid:
		var blockers: Array[String] = []
		if build.get("cooler","") != "":
			blockers.append(build.cooler)
		if build.get("ram", []).size() > 0:
			blockers.append("ram")
		if blockers.size() > 0:
			return {"success":false,"reason":"HAS_CHILD","related":blockers}
	return {"success":true,"reason":"","related":[]}

static func apply_paste(build: Dictionary) -> Dictionary:
	if build.get("mains", false):
		return {"success":false,"reason":"MAINS_CONNECTED","related":[]}
	if build.get("cooler","") != "":
		return {"success":false,"reason":"COOLER_BLOCKS","related":[build.cooler]}
	if build.get("cpu","") == "":
		return {"success":false,"reason":"CPU_MISSING","related":["cpu"]}
	var candidate := build.duplicate(true)
	candidate.pasted = true
	return {"success":true,"reason":"","related":[],"build":candidate}
