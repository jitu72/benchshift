extends Node3D

var mode := "career"
var session: BenchshiftSession
var camera: Camera3D
var panel: MeshInstance3D
var gpu_node: MeshInstance3D
var lead_node: MeshInstance3D
var ui: Control
var status: Label
var hint: Label
var report_panel: PanelContainer
var receipt_panel: PanelContainer
var pick_controller: Node
var orbit_yaw := 0.0
var orbit_pitch := -12.0

func _ready() -> void:
	session = BenchshiftSession.new()
	var profile := SaveStore.load_profile()
	if !profile.is_empty():
		session.revision = int(profile.get("generation",0))
		session.wallet = int(profile.get("wallet",0))
		session.reputation = int(profile.get("reputation",0))
		var saved_build: Variant = profile.get("build", {})
		if saved_build is Dictionary:
			session.build = saved_build
			# Persistence restores a physically safe, powered-off machine.
			session.build.mains = false
			session.build.power = "off"
	session.committed.connect(_on_committed)
	session.rejected.connect(_on_rejected)
	_build_scene()
	_build_ui()
	if mode == "career":
		session.active_job = "job01"
	_restore_report()

func _build_scene() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#10161d")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#8ca8ba")
	env.ambient_light_energy = 0.35
	environment.environment = env
	add_child(environment)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("#ffd2a0")
	sun.light_energy = 2.2
	sun.rotation_degrees = Vector3(-35, -28, 0)
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.light_color = Color("#69a8c8")
	fill.light_energy = 1.1
	fill.rotation_degrees = Vector3(-20, 145, 0)
	add_child(fill)

	camera = Camera3D.new()
	camera.current = true
	camera.look_at_from_position(Vector3(4.2, 3.0, 5.8), Vector3(0, 1.15, 0), Vector3.UP)
	camera.fov = 40
	add_child(camera)

	var bench := MeshInstance3D.new()
	bench.mesh = BoxMesh.new()
	bench.mesh.size = Vector3(5.8, 0.12, 3.2)
	bench.position = Vector3(0, -0.5, 0)
	bench.set_surface_override_material(0, _mat(Color("#8b5f3a"), 0.7))
	add_child(bench)

	var case_node := MeshInstance3D.new()
	case_node.mesh = BoxMesh.new()
	case_node.mesh.size = Vector3(3.0, 3.4, 2.8)
	case_node.position = Vector3(0, 1.2, 0)
	case_node.set_surface_override_material(0, _mat(Color("#20272d"), 0.45))
	add_child(case_node)

	panel = MeshInstance3D.new()
	panel.mesh = BoxMesh.new()
	panel.mesh.size = Vector3(3.05, 3.45, 0.08)
	panel.position = Vector3(0, 1.2, 1.44)
	panel.set_surface_override_material(0, _mat(Color("#303a42"), 0.5))
	add_child(panel)

	_add_board()
	_add_gpu()
	_add_lead()
	pick_controller = preload("res://bench/pick_controller.gd").new()
	pick_controller.configure(camera)
	pick_controller.target_selected.connect(_on_pick_target)
	add_child(pick_controller)
	_tag_pick_targets()

func _add_board() -> void:
	var board := MeshInstance3D.new()
	board.mesh = BoxMesh.new()
	board.mesh.size = Vector3(2.0, 0.06, 1.7)
	board.position = Vector3(0, 0.9, 0.25)
	board.rotation_degrees.y = 0
	board.set_surface_override_material(0, _mat(Color("#15565a"), 0.4))
	add_child(board)
	for x in [-0.55, 0.55]:
		var ram := MeshInstance3D.new()
		ram.mesh = BoxMesh.new()
		ram.mesh.size = Vector3(0.16, 0.9, 0.12)
		ram.position = Vector3(x, 1.15, -0.15)
		ram.set_surface_override_material(0, _mat(Color("#2c87a0"), 0.3))
		add_child(ram)
	var cpu := MeshInstance3D.new()
	cpu.mesh = BoxMesh.new()
	cpu.mesh.size = Vector3(0.7, 0.15, 0.7)
	cpu.position = Vector3(-0.15, 1.22, -0.35)
	cpu.set_surface_override_material(0, _mat(Color("#d9c8a5"), 0.5))
	add_child(cpu)

func _add_gpu() -> void:
	gpu_node = MeshInstance3D.new()
	gpu_node.mesh = BoxMesh.new()
	gpu_node.mesh.size = Vector3(1.55, 0.32, 0.7)
	gpu_node.position = Vector3(0.15, 0.45, 0.45)
	gpu_node.set_surface_override_material(0, _mat(Color("#262c32"), 0.35))
	add_child(gpu_node)
	var fan_positions := [-0.48, 0.48]
	for x in fan_positions:
		var fan := MeshInstance3D.new()
		fan.mesh = CylinderMesh.new()
		fan.mesh.height = 0.03
		fan.mesh.top_radius = 0.22
		fan.mesh.bottom_radius = 0.22
		fan.position = Vector3(gpu_node.position.x + x, gpu_node.position.y + 0.18, gpu_node.position.z)
		fan.rotation_degrees.x = 90
		fan.set_surface_override_material(0, _mat(Color("#12171b"), 0.5))
		add_child(fan)

func _add_lead() -> void:
	lead_node = MeshInstance3D.new()
	lead_node.visible = false
	add_child(lead_node)

func _build_ui() -> void:
	ui = Control.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ui)

	var top := PanelContainer.new()
	top.position = Vector2(0, 0)
	top.size = Vector2(1280, 56)
	ui.add_child(top)
	status = Label.new()
	status.position = Vector2(16, 14)
	status.text = "BENCHSHIFT  |  Silent Screen  |  Off • Unplugged  |  5 cr left"
	status.add_theme_font_size_override("font_size", 18)
	ui.add_child(status)

	hint = Label.new()
	hint.position = Vector2(16, 60)
	hint.text = "VGA fault: GPU appears underwired"
	hint.add_theme_color_override("font_color", Color("#ffc46b"))
	ui.add_child(hint)

	var actions := VBoxContainer.new()
	actions.position = Vector2(950, 72)
	actions.size = Vector2(314, 520)
	actions.add_theme_constant_override("separation", 8)
	ui.add_child(actions)
	var objective := Label.new()
	objective.text = "Job objectives\n• Reach desktop\n• Arena score >= 60"
	objective.add_theme_font_size_override("font_size", 20)
	actions.add_child(objective)
	_add_ui_button(actions, "Open / close panel", _toggle_panel)
	_add_ui_button(actions, "Connect PCIe8 lead", _connect_lead)
	_add_ui_button(actions, "Restore mains", _restore_mains)
	_add_ui_button(actions, "Run Arena", _run_arena)
	_add_ui_button(actions, "Submit job", _submit_job)
	_add_ui_button(actions, "Undo last change", _undo)
	_add_ui_button(actions, "Save profile", _save_profile)
	_add_ui_button(actions, "Back to menu", _back_menu)

	report_panel = PanelContainer.new()
	report_panel.position = Vector2(16, 610)
	report_panel.size = Vector2(600, 94)
	ui.add_child(report_panel)
	var report_label := Label.new()
	report_label.name = "ReportLabel"
	report_label.position = Vector2(12, 12)
	report_label.text = "No test run"
	report_panel.add_child(report_label)

	receipt_panel = PanelContainer.new()
	receipt_panel.position = Vector2(400, 220)
	receipt_panel.size = Vector2(480, 280)
	receipt_panel.visible = false
	ui.add_child(receipt_panel)
	var receipt_label := Label.new()
	receipt_label.name = "ReceiptLabel"
	receipt_label.position = Vector2(16, 16)
	receipt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	receipt_label.size = Vector2(448, 248)
	receipt_panel.add_child(receipt_label)
	_add_ui_button(actions, "Close receipt", _close_receipt)

	var tray := PanelContainer.new()
	tray.position = Vector2(16, 560)
	tray.size = Vector2(900, 132)
	ui.add_child(tray)
	var tray_label := Label.new()
	tray_label.position = Vector2(12, 8)
	tray_label.text = "PARTS TRAY"
	tray_label.add_theme_font_size_override("font_size", 20)
	tray.add_child(tray_label)
	var tray_row := HBoxContainer.new()
	tray_row.position = Vector2(12, 42)
	tray_row.add_theme_constant_override("separation", 8)
	tray.add_child(tray_row)
	_add_part_card(tray_row, "Reed 8", "8 GB • R4")
	_add_part_card(tray_row, "Arclet S", "GPU • 210 mm")

func _add_ui_button(parent: Node, text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(260, 40)
	button.pressed.connect(callback)
	parent.add_child(button)

func _add_part_card(parent: Node, title: String, detail: String) -> void:
	var card := Button.new()
	card.text = title + "\n" + detail
	card.custom_minimum_size = Vector2(160, 72)
	card.pressed.connect(func() -> void:
		hint.text = title + " selected • Choose a compatible anchor"
	)
	parent.add_child(card)

func _mat(color: Color, roughness: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = 0.15
	return mat

func _tag_pick_targets() -> void:
	_make_pick_proxy(panel, "case.panel")
	_make_pick_proxy(gpu_node, "gpu.arclet_s")

func _make_pick_proxy(visual: Node3D, target_id: String) -> void:
	if visual == null:
		return
	visual.set_meta("target_id", target_id)
	var body := StaticBody3D.new()
	body.set_meta("target_id", target_id)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	if visual.mesh is BoxMesh:
		box.size = visual.mesh.size
	shape.shape = box
	body.add_child(shape)
	visual.add_child(body)

func _on_pick_target(target_id: String) -> void:
	match target_id:
		"case.panel":
			hint.text = "Side panel selected"
		"gpu.arclet_s":
			hint.text = "GPU selected • Power socket PWR_1"
		_:
			hint.text = "Selected " + target_id

func _toggle_panel() -> void:
	session.execute({"id":"panel","expected_revision":session.revision,"action":"TogglePanel","payload":{}})

func _connect_lead() -> void:
	session.execute({
		"id":"c1","expected_revision":session.revision,"action":"Connect",
		"source":"psu.pcie1","destination":"gpu.pwr1"
	})

func _restore_mains() -> void:
	session.execute({
		"id":"power","expected_revision":session.revision,"action":"SetPower",
		"mains":!session.build.mains
	})

func _run_arena() -> void:
	var result := session.execute({
		"id":"arena","expected_revision":session.revision,"action":"RunTest","workload":"Arena"
	})
	_restore_report()

func _submit_job() -> void:
	var result := session.execute({
		"id":"submit","expected_revision":session.revision,"action":"SubmitJob"
	})
	if result.success:
		hint.text = "Delivered • Wallet: %d credits • Reputation: %d" % [session.wallet, session.reputation]
		_save_profile()
		_show_receipt()

func _undo() -> void:
	session.execute({
		"id":"undo","expected_revision":session.revision,"action":"Undo"
	})

func _show_receipt() -> void:
	if session.receipts.is_empty():
		return
	var receipt: Dictionary = session.receipts.back()
	var receipt_label := receipt_panel.get_node_or_null("ReceiptLabel")
	if receipt_label != null:
		receipt_label.text = "BENCHSHIFT SERVICE RECEIPT\n\nJob: %s\nLabor fee: %d credits\nWallet: %d credits\nReputation: %d\n\nBaseline: %s\nFinal: %s\n\nRun recorded once." % [
			str(receipt.get("job_id","")),
			int(receipt.get("fee",0)),
			int(receipt.get("wallet",0)),
			int(receipt.get("reputation",0)),
			str(receipt.get("baseline",{}).get("status","")),
			str(receipt.get("final",{}).get("status",""))
		]
	receipt_panel.visible = true

func _close_receipt() -> void:
	receipt_panel.visible = false

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.ctrl_pressed and event.keycode == KEY_Z:
			_undo()
			return
		match event.keycode:
			KEY_F:
				camera.look_at_from_position(Vector3(4.2,3.0,5.8), Vector3(0,1.15,0), Vector3.UP)
			KEY_R:
				camera.position = Vector3(4.2,3.0,5.8)
				camera.look_at(Vector3(0,1.15,0))
			KEY_ESCAPE:
				_close_receipt()
			KEY_LEFT:
				camera.rotate(Vector3.UP, 0.08)
			KEY_RIGHT:
				camera.rotate(Vector3.UP, -0.08)
			KEY_UP:
				camera.rotate_object_local(Vector3.RIGHT, 0.06)
			KEY_DOWN:
				camera.rotate_object_local(Vector3.RIGHT, -0.06)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.position += camera.position.direction_to(Vector3(0,1.15,0)) * 0.15
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.position -= camera.position.direction_to(Vector3(0,1.15,0)) * 0.15
	elif event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			camera.rotate(Vector3.UP, -event.relative.x * 0.004)
			camera.rotate_object_local(Vector3.RIGHT, -event.relative.y * 0.004)
		elif event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			var right: Vector3 = camera.global_transform.basis.x * event.relative.x * -0.002
			var up: Vector3 = camera.global_transform.basis.y * event.relative.y * 0.002
			camera.global_position += right + up

func _save_profile() -> void:
	var profile := {
		"schema":1,"generation":session.revision,
		"wallet":session.wallet,"reputation":session.reputation,
		"build":session.build,"active_job":session.active_job
	}
	hint.text = "Profile saved" if SaveStore.save_profile(profile) else "Save failed"

func _back_menu() -> void:
	get_parent().call("_build_menu")

func _on_committed(command: Dictionary, revision: int) -> void:
	_restore_report()

func _on_rejected(reason: String) -> void:
	hint.text = "Blocked: " + reason
	hint.add_theme_color_override("font_color", Color("#ff8080"))

func _restore_report() -> void:
	panel.visible = bool(session.build.panel_closed)
	lead_node.visible = bool(session.build.gpu_lead_connected)
	var lead_mesh := ImmediateMesh.new()
	lead_node.mesh = lead_mesh
	status.text = "BENCHSHIFT  |  %s  |  %s  |  %d cr left" % [
		session.active_job.capitalize() if session.active_job != "" else mode.capitalize(),
		("On • Mains" if session.build.mains else "Off • Unplugged"),
		5 if mode == "career" else 999
	]
	if session.build.gpu_lead_connected:
		hint.text = "PCIe8 lead connected • Run Arena"
		hint.add_theme_color_override("font_color", Color("#71d99e"))
		var draw_mesh := ImmediateMesh.new()
		lead_mesh = draw_mesh
		lead_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
		lead_mesh.surface_set_color(Color("#55d9e8"))
		lead_mesh.surface_add_vertex(Vector3(-1.2, 0.1, 1.15))
		lead_mesh.surface_add_vertex(Vector3(0.8, 0.45, 0.8))
		lead_mesh.surface_end()
		lead_node.mesh = lead_mesh
	elif !session.build.panel_closed:
		hint.text = "Panel open • Select the GPU power socket"
	else:
		hint.text = "VGA fault: GPU appears underwired"
		hint.add_theme_color_override("font_color", Color("#ffc46b"))
	var report := session.latest_report
	if report:
		status.text += "  |  %s" % str(report.status).capitalize()
		var report_label := report_panel.get_node_or_null("ReportLabel")
		if report_label != null:
			var metrics: Dictionary = report.get("metrics", {})
			report_label.text = "Draw %s W  •  Score %s  •  Peak %s C  •  %s" % [
				str(metrics.get("draw","—")),
				str(metrics.get("score","—")),
				str(metrics.get("peak_temp","—")),
				str(report.status).capitalize()
			]
