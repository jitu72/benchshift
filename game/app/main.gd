extends Control

const Workshop = preload("res://bench/workshop.gd")
var workshop: Node
var overlay: PanelContainer
var title_label: Label
var status_label: Label
var action_label: Label

func _ready() -> void:
	_build_menu()

func _build_menu() -> void:
	for child in get_children():
		child.queue_free()
	var bg := ColorRect.new()
	bg.color = Color("#10161d")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var menu := VBoxContainer.new()
	menu.position = Vector2(56, 72)
	menu.size = Vector2(420, 560)
	add_child(menu)
	title_label = Label.new()
	title_label.text = "BENCHSHIFT"
	title_label.add_theme_font_size_override("font_size", 40)
	menu.add_child(title_label)
	var subtitle := Label.new()
	subtitle.text = "PC BUILD & REPAIR"
	subtitle.add_theme_color_override("font_color", Color("#55d9e8"))
	menu.add_child(subtitle)
	menu.add_theme_constant_override("separation", 12)
	_add_button(menu, "Career", _open_career)
	_add_button(menu, "Free Build", _open_free_build)
	_add_button(menu, "Settings", _open_settings)
	_add_button(menu, "Quit", func() -> void: get_tree().quit())

func _add_button(parent: Node, text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(260, 48)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _open_career() -> void:
	for child in get_children():
		child.queue_free()
	var profile := SaveStore.load_profile()
	var completed: Dictionary = {}
	for run_id in profile.get("completed_runs", []):
		completed[str(run_id)] = true
	var background := ColorRect.new()
	background.color = Color("#10161d")
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var panel := VBoxContainer.new()
	panel.position = Vector2(56, 72)
	panel.size = Vector2(760, 580)
	panel.add_theme_constant_override("separation", 12)
	add_child(panel)
	var heading := Label.new()
	heading.text = "Career Inbox"
	heading.add_theme_font_size_override("font_size", 32)
	panel.add_child(heading)
	_add_job_card_if_unlocked(panel, "01  Silent Screen", "Reach desktop and Arena >= 60  |  Fee 35  |  Cap 0", "job01", completed)
	_add_job_card_if_unlocked(panel, "02  After Class", "16 GB RAM and Arena >= 60  |  Fee 55  |  Cap 30", "job02", completed)
	_add_job_card_if_unlocked(panel, "03  Overnight Render", "Render >= 90 and peak < 75 C  |  Fee 85  |  Cap 50", "job03", completed)
	_add_job_card_if_unlocked(panel, "04  Missing Drive Link", "Successful boot and Arena >= 60  |  Fee 40", "job04", completed)
	_add_job_card_if_unlocked(panel, "05  Quiet Compact Build", "16 GB, Render >= 60, peak < 60 C  |  Fee 95", "job05", completed)
	_add_job_card_if_unlocked(panel, "06  Derated Supply", "Healthy PSU and Arena >= 100  |  Fee 110", "job06", completed)
	var back := Button.new()
	back.text = "Back"
	back.custom_minimum_size = Vector2(260, 44)
	back.pressed.connect(_build_menu)
	panel.add_child(back)

func _add_job_card(parent: Node, title: String, details: String, job_id: String) -> void:
	var button := Button.new()
	button.text = title + "\n" + details
	button.custom_minimum_size = Vector2(720, 64)
	button.pressed.connect(func() -> void:
		_open_workshop("career")
		workshop.session.active_job = job_id
		workshop._restore_report()
	)
	parent.add_child(button)

func _add_job_card_if_unlocked(parent: Node, title: String, details: String, job_id: String, completed: Dictionary) -> void:
	var unlocked := false
	match job_id:
		"job01":
			unlocked = true
		"job02":
			unlocked = completed.has("job01")
		"job03":
			unlocked = completed.has("job01") and completed.has("job02")
		"job04","job05","job06":
			unlocked = completed.has("job01") and completed.has("job02") and completed.has("job03")
	if !unlocked:
		var locked := Button.new()
		locked.text = title + "\nLocked • Complete preceding jobs"
		locked.custom_minimum_size = Vector2(720,64)
		locked.disabled = true
		parent.add_child(locked)
		return
	_add_job_card(parent, title, details, job_id)

func _open_free_build() -> void:
	_open_workshop("sandbox")

func _open_settings() -> void:
	for child in get_children():
		child.queue_free()
	var background := ColorRect.new()
	background.color = Color("#10161d")
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var panel := VBoxContainer.new()
	panel.position = Vector2(56,72)
	panel.add_theme_constant_override("separation",12)
	add_child(panel)
	var heading := Label.new()
	heading.text = "Settings"
	heading.add_theme_font_size_override("font_size",32)
	panel.add_child(heading)
	var settings := SaveStore.load_settings()
	var scale_label := Label.new()
	scale_label.text = "UI scale: %d%%" % int(settings.get("ui_scale",100))
	panel.add_child(scale_label)
	var mute_button := Button.new()
	mute_button.text = "Sound: " + ("Muted" if bool(settings.get("mute",false)) else "On")
	mute_button.custom_minimum_size = Vector2(260,44)
	mute_button.pressed.connect(func() -> void:
		settings.mute = !bool(settings.get("mute",false))
		mute_button.text = "Sound: " + ("Muted" if settings.mute else "On")
		SaveStore.save_settings(settings)
	)
	panel.add_child(mute_button)
	var scale_button := Button.new()
	scale_button.text = "UI scale: %d%%" % int(settings.get("ui_scale",100))
	scale_button.custom_minimum_size = Vector2(260,44)
	scale_button.pressed.connect(func() -> void:
		var scale: int = int(settings.get("ui_scale",100))
		scale = 150 if scale == 100 else 100
		settings.ui_scale = scale
		scale_button.text = "UI scale: %d%%" % scale
		SaveStore.save_settings(settings)
	)
	panel.add_child(scale_button)
	var motion_button := Button.new()
	motion_button.text = "Motion: " + ("Reduced" if bool(settings.get("reduced_motion",false)) else "Standard")
	motion_button.custom_minimum_size = Vector2(260,44)
	motion_button.pressed.connect(func() -> void:
		settings.reduced_motion = !bool(settings.get("reduced_motion",false))
		motion_button.text = "Motion: " + ("Reduced" if settings.reduced_motion else "Standard")
		SaveStore.save_settings(settings)
	)
	panel.add_child(motion_button)
	var back := Button.new()
	back.text = "Back"
	back.custom_minimum_size = Vector2(260,44)
	back.pressed.connect(_build_menu)
	panel.add_child(back)

func _open_workshop(mode: String) -> void:
	for child in get_children():
		child.queue_free()
	workshop = Workshop.new()
	workshop.name = "Workshop"
	workshop.mode = mode
	add_child(workshop)
