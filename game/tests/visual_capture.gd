extends SceneTree

var frames := 0
var captured := false
var workshop: Node

func _init() -> void:
	get_root().content_scale_size = Vector2i(1920, 1080)
	get_root().size = Vector2i(1920, 1080)
	call_deferred("_start")

func _start() -> void:
	workshop = preload("res://bench/workshop.gd").new()
	workshop.name = "VisualCaptureWorkshop"
	workshop.mode = "career"
	root.add_child(workshop)
	await process_frame
	_initialize_mission02()
	for i in range(30):
		await process_frame
	await process_frame
	_capture()

func _initialize_mission02() -> void:
	if workshop == null:
		return
	var session: BenchshiftSession = workshop.session
	session.mode = "career"
	session.active_job = "job02"
	session.build.mains = false
	session.build.power = "off"
	session.build.panel_closed = false
	session.build.ram = ["ram.r4.8"]
	session.latest_report = {}
	workshop._restore_report()
	if workshop.has_method("_set_reference_camera"):
		workshop._set_reference_camera()

func _capture() -> void:
	if captured:
		return
	await process_frame
	var image: Image = root.get_texture().get_image()
	if image == null:
		quit(1)
		return
	image.flip_y()
	var dir := DirAccess.open("../docs/visual_review/before")
	if dir == null:
		DirAccess.make_dir_recursive_absolute("../docs/visual_review/before")
	var path := "../docs/visual_review/before/gameplay_1080p.png"
	var error: Error = image.save_png(path)
	if error != OK:
		print("FAIL: visual capture write: ", error)
		quit(1)
		return
	captured = true
	print("PASS: visual capture ", path)
	quit(0)
