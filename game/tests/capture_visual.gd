extends SceneTree

func _init() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var workshop_script := load("res://bench/workshop.gd")
	var workshop: Node = workshop_script.new()
	workshop.mode = "career"
	root.add_child(workshop)
	await process_frame
	await process_frame
	await process_frame
	var texture := root.get_viewport().get_texture()
	if texture == null:
		print("VISUAL_CAPTURE_UNAVAILABLE: no rendered viewport texture")
		quit(2)
		return
	var image: Image = texture.get_image()
	var path := "res://../docs/visual_review/workshop.png"
	var absolute := ProjectSettings.globalize_path(path)
	var dir := DirAccess.open(ProjectSettings.globalize_path("res://../docs"))
	if dir != null:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../docs/visual_review"))
	var error := image.save_png(absolute)
	print("VISUAL_CAPTURE: " + absolute)
	print("SAVE_ERROR: " + str(error))
	quit(0 if error == OK else 1)
