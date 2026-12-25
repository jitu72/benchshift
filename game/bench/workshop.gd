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
var fan_nodes: Array[Node3D] = []
var ram_ghost: MeshInstance3D
var ram_b2_marker: MeshInstance3D
var ram_tooltip: Label
var reference_camera_position := Vector3(4.2, 3.25, 6.2)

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
		session.active_job = "job02"
		session.build.mains = false
		session.build.power = "off"
		session.build.panel_closed = false
		session.build.ram = ["ram.r4.8"]
	_restore_report()

func _tube_mesh(a: Vector3, b: Vector3, c: Vector3, radius: float) -> Mesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points := PackedVector3Array()
	var rings := 6
	for i in range(9):
		var t := float(i) / 8.0
		var p := a * (1.0-t)*(1.0-t) + b * 2.0*(1.0-t)*t + c * t*t
		points.append(p)
	for i in range(points.size() - 1):
		var tangent := (points[i+1] - points[i]).normalized()
		var side := tangent.cross(Vector3.UP).normalized()
		if side.length_squared() < 0.1:
			side = tangent.cross(Vector3.RIGHT).normalized()
		var up := tangent.cross(side).normalized()
		for j in range(rings):
			var angle0 := TAU * j / rings
			var angle1 := TAU * (j + 1) / rings
			var p00 := points[i] + side * cos(angle0)*radius + up * sin(angle0)*radius
			var p01 := points[i] + side * cos(angle1)*radius + up * sin(angle1)*radius
			var p10 := points[i+1] + side * cos(angle0)*radius + up * sin(angle0)*radius
			var p11 := points[i+1] + side * cos(angle1)*radius + up * sin(angle1)*radius
			surface.add_vertex(p00)
			surface.add_vertex(p10)
			surface.add_vertex(p11)
			surface.add_vertex(p00)
			surface.add_vertex(p11)
			surface.add_vertex(p01)
	surface.index()
	surface.generate_normals()
	return surface.commit()

func _build_scene() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#0d1621")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#91aabd")
	env.ambient_light_energy = 0.48
	environment.environment = env
	add_child(environment)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("#ffd2a0")
	sun.light_energy = 2.2
	sun.rotation_degrees = Vector3(-35, -28, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.light_color = Color("#69a8c8")
	fill.light_energy = 1.35
	fill.rotation_degrees = Vector3(-20, 145, 0)
	fill.shadow_enabled = false
	add_child(fill)

	camera = Camera3D.new()
	camera.current = true
	camera.look_at_from_position(reference_camera_position, Vector3(0, 1.05, 0), Vector3.UP)
	camera.fov = 40
	add_child(camera)

	var bench := MeshInstance3D.new()
	bench.mesh = BoxMesh.new()
	bench.mesh.size = Vector3(6.8, 0.16, 4.1)
	bench.position = Vector3(0, -0.58, 0)
	bench.set_surface_override_material(0, _mat(Color("#8b5f3a"), 0.58))
	add_child(bench)

	_add_repair_mat()
	_add_case()
	_add_board()
	_add_cooler()
	_add_gpu()
	_add_psu()
	_add_ram_preview()
	_add_cables()
	_add_workshop_props()
	_add_lead()
	pick_controller = preload("res://bench/pick_controller.gd").new()
	pick_controller.configure(camera)
	pick_controller.target_selected.connect(_on_pick_target)
	add_child(pick_controller)
	_tag_pick_targets()

func _add_repair_mat() -> void:
	var mat := MeshInstance3D.new()
	mat.mesh = BoxMesh.new()
	mat.mesh.size = Vector3(5.4, 0.025, 3.15)
	mat.position = Vector3(-0.15, -0.49, 0.12)
	mat.set_surface_override_material(0, _mat(Color("#20252a"), 0.88))
	add_child(mat)
	for x in range(-24, 25, 3):
		var line := MeshInstance3D.new()
		line.mesh = BoxMesh.new()
		line.mesh.size = Vector3(0.006, 0.003, 3.12)
		line.position = Vector3(-0.15 + x * 0.1, -0.474, 0.12)
		line.set_surface_override_material(0, _mat(Color("#3b454c"), 0.9))
		add_child(line)
	for z in range(-14, 15, 3):
		var line := MeshInstance3D.new()
		line.mesh = BoxMesh.new()
		line.mesh.size = Vector3(5.36, 0.003, 0.006)
		line.position = Vector3(-0.15, -0.473, 0.12 + z * 0.1)
		line.set_surface_override_material(0, _mat(Color("#3b454c"), 0.9))
		add_child(line)

func _add_case() -> void:
	var case_node := MeshInstance3D.new()
	case_node.mesh = BoxMesh.new()
	case_node.mesh.size = Vector3(3.15, 3.42, 2.62)
	case_node.position = Vector3(0, 1.15, -0.1)
	case_node.set_surface_override_material(0, _mat(Color("#1e252b"), 0.48))
	add_child(case_node)
	panel = MeshInstance3D.new()
	panel.mesh = BoxMesh.new()
	panel.mesh.size = Vector3(3.05, 3.45, 0.08)
	panel.position = Vector3(0, 1.15, 1.29)
	panel.set_surface_override_material(0, _mat(Color("#303940"), 0.5))
	add_child(panel)
	for x in [-1.52, 1.52]:
		var rail := MeshInstance3D.new()
		rail.mesh = BoxMesh.new()
		rail.mesh.size = Vector3(0.08, 3.48, 0.12)
		rail.position = Vector3(x, 1.15, -0.1)
		rail.set_surface_override_material(0, _mat(Color("#3b4348"), 0.38))
		add_child(rail)
	var shroud := MeshInstance3D.new()
	shroud.mesh = BoxMesh.new()
	shroud.mesh.size = Vector3(3.0, 0.62, 1.1)
	shroud.position = Vector3(0, -0.08, -0.38)
	shroud.set_surface_override_material(0, _mat(Color("#171c20"), 0.55))
	add_child(shroud)
	var front := MeshInstance3D.new()
	front.mesh = BoxMesh.new()
	front.mesh.size = Vector3(0.10, 3.25, 2.46)
	front.position = Vector3(1.58, 1.15, -0.1)
	front.set_surface_override_material(0, _mat(Color("#171c20"), 0.62))
	add_child(front)
	for z in range(-11, 12, 2):
		for y in range(-15, 15, 2):
			var hole := MeshInstance3D.new()
			hole.mesh = CylinderMesh.new()
			hole.mesh.height = 0.012
			hole.mesh.top_radius = 0.045
			hole.mesh.bottom_radius = 0.045
			hole.position = Vector3(1.64, 1.15 + y * 0.1, -0.1 + z * 0.1)
			hole.rotation_degrees.z = 90
			hole.set_surface_override_material(0, _mat(Color("#07090b"), 0.55))
			add_child(hole)

func _add_board() -> void:
	var board := MeshInstance3D.new()
	board.mesh = BoxMesh.new()
	board.mesh.size = Vector3(2.15, 0.07, 1.82)
	board.position = Vector3(-0.05, 0.88, 0.18)
	board.rotation_degrees.y = 0
	board.set_surface_override_material(0, _mat(Color("#15575a"), 0.36))
	add_child(board)
	for x in [-0.70, -0.42]:
		_add_ram_slot(x, 1.28, -0.05)
	for x in [-0.62, -0.34, -0.06, 0.22, 0.50]:
		var vrm := MeshInstance3D.new()
		vrm.mesh = BoxMesh.new()
		vrm.mesh.size = Vector3(0.12, 0.16, 0.12)
		vrm.position = Vector3(x, 1.02, -0.58)
		vrm.set_surface_override_material(0, _mat(Color("#20272b"), 0.42))
		add_child(vrm)
	for i in range(14):
		var trace := MeshInstance3D.new()
		trace.mesh = BoxMesh.new()
		trace.mesh.size = Vector3(0.012, 0.008, 0.55 + (i % 4) * 0.08)
		trace.position = Vector3(-0.80 + (i % 7) * 0.27, 0.921, 0.15 + (i / 7) * 0.48)
		trace.set_surface_override_material(0, _mat(Color("#b47a46"), 0.42))
		add_child(trace)
	var cpu := MeshInstance3D.new()
	cpu.mesh = BoxMesh.new()
	cpu.mesh.size = Vector3(0.7, 0.15, 0.7)
	cpu.position = Vector3(-0.15, 1.22, -0.35)
	cpu.set_surface_override_material(0, _mat(Color("#c2aa75"), 0.32))
	add_child(cpu)

func _add_ram_slot(x: float, y: float, z: float) -> void:
	var slot := MeshInstance3D.new()
	slot.mesh = BoxMesh.new()
	slot.mesh.size = Vector3(0.14, 0.92, 0.10)
	slot.position = Vector3(x, y, z)
	slot.set_surface_override_material(0, _mat(Color("#5f9c98"), 0.28))
	add_child(slot)
	for side in [-1, 1]:
		var clip := MeshInstance3D.new()
		clip.mesh = BoxMesh.new()
		clip.mesh.size = Vector3(0.035, 0.15, 0.12)
		clip.position = Vector3(x + side * 0.085, y - 0.38, z)
		clip.set_surface_override_material(0, _mat(Color("#d4d8d4"), 0.25))
		add_child(clip)

func _add_gpu() -> void:
	gpu_node = MeshInstance3D.new()
	gpu_node.mesh = BoxMesh.new()
	gpu_node.mesh.size = Vector3(1.62, 0.38, 0.72)
	gpu_node.position = Vector3(0.15, 0.38, 0.48)
	gpu_node.set_surface_override_material(0, _mat(Color("#252c31"), 0.38))
	add_child(gpu_node)
	var backplate := MeshInstance3D.new()
	backplate.mesh = BoxMesh.new()
	backplate.mesh.size = Vector3(1.68, 0.06, 0.78)
	backplate.position = Vector3(0.15, 0.18, 0.48)
	backplate.set_surface_override_material(0, _mat(Color("#151a1d"), 0.4))
	add_child(backplate)
	var fan_positions := [-0.48, 0.48]
	for x in fan_positions:
		var fan := MeshInstance3D.new()
		fan.mesh = CylinderMesh.new()
		fan.mesh.height = 0.03
		fan.mesh.top_radius = 0.22
		fan.mesh.bottom_radius = 0.22
		fan.position = Vector3(gpu_node.position.x + x, gpu_node.position.y + 0.21, gpu_node.position.z)
		fan.rotation_degrees.x = 90
		fan.set_surface_override_material(0, _mat(Color("#101519"), 0.48))
		add_child(fan)
		_add_fan_blades(fan, fan.position)
	var label := MeshInstance3D.new()
	label.mesh = BoxMesh.new()
	label.mesh.size = Vector3(0.58, 0.015, 0.16)
	label.position = Vector3(0.15, 0.595, 0.48)
	label.set_surface_override_material(0, _mat(Color("#c8c5b7"), 0.42))
	add_child(label)

func _add_fan_blades(parent: Node3D, center: Vector3) -> void:
	for i in range(7):
		var blade := MeshInstance3D.new()
		blade.mesh = BoxMesh.new()
		blade.mesh.size = Vector3(0.055, 0.012, 0.16)
		blade.position = center + Vector3(cos(i * TAU / 7.0) * 0.11, 0.005, sin(i * TAU / 7.0) * 0.11)
		blade.rotation_degrees.y = rad_to_deg(i * TAU / 7.0)
		blade.set_surface_override_material(0, _mat(Color("#283139"), 0.5))
		parent.add_child(blade)
	fan_nodes.append(parent)

func _add_cooler() -> void:
	var cooler := MeshInstance3D.new()
	cooler.mesh = BoxMesh.new()
	cooler.mesh.size = Vector3(0.78, 1.28, 0.30)
	cooler.position = Vector3(-0.15, 1.72, -0.48)
	cooler.set_surface_override_material(0, _mat(Color("#7d8587"), 0.30))
	add_child(cooler)
	for i in range(14):
		var fin := MeshInstance3D.new()
		fin.mesh = BoxMesh.new()
		fin.mesh.size = Vector3(0.72, 0.018, 0.28)
		fin.position = Vector3(-0.15, 1.18 + i * 0.078, -0.48)
		fin.set_surface_override_material(0, _mat(Color("#a0a5a3"), 0.26))
		add_child(fin)
	for x in [-0.42, 0.12]:
		var pipe := MeshInstance3D.new()
		pipe.mesh = CylinderMesh.new()
		pipe.mesh.height = 0.95
		pipe.mesh.top_radius = 0.025
		pipe.mesh.bottom_radius = 0.025
		pipe.position = Vector3(x, 1.48, -0.64)
		pipe.set_surface_override_material(0, _mat(Color("#b47a46"), 0.25))
		add_child(pipe)
	var cooler_fan := MeshInstance3D.new()
	cooler_fan.mesh = CylinderMesh.new()
	cooler_fan.mesh.height = 0.035
	cooler_fan.mesh.top_radius = 0.34
	cooler_fan.mesh.bottom_radius = 0.34
	cooler_fan.position = Vector3(-0.15, 1.78, -0.20)
	cooler_fan.rotation_degrees.x = 90
	cooler_fan.set_surface_override_material(0, _mat(Color("#11171a"), 0.50))
	add_child(cooler_fan)
	_add_fan_blades(cooler_fan, cooler_fan.position)

func _add_psu() -> void:
	var psu := MeshInstance3D.new()
	psu.mesh = BoxMesh.new()
	psu.mesh.size = Vector3(1.18, 0.62, 1.18)
	psu.position = Vector3(0.55, -0.12, -0.34)
	psu.set_surface_override_material(0, _mat(Color("#1a2024"), 0.44))
	add_child(psu)
	var grill := MeshInstance3D.new()
	grill.mesh = CylinderMesh.new()
	grill.mesh.height = 0.025
	grill.mesh.top_radius = 0.38
	grill.mesh.bottom_radius = 0.38
	grill.position = Vector3(0.55, -0.12, 0.26)
	grill.rotation_degrees.x = 90
	grill.set_surface_override_material(0, _mat(Color("#0d1113"), 0.55))
	add_child(grill)

func _add_ram_preview() -> void:
	ram_ghost = MeshInstance3D.new()
	ram_ghost.mesh = BoxMesh.new()
	ram_ghost.mesh.size = Vector3(0.16, 0.92, 0.12)
	ram_ghost.position = Vector3(-0.42, 1.28, -0.05)
	var ghost_mat := StandardMaterial3D.new()
	ghost_mat.albedo_color = Color(0.25, 0.90, 0.95, 0.46)
	ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost_mat.emission_enabled = true
	ghost_mat.emission = Color("#55d9e8")
	ghost_mat.emission_energy_multiplier = 0.9
	ghost_mat.roughness = 0.22
	ram_ghost.set_surface_override_material(0, ghost_mat)
	add_child(ram_ghost)
	ram_b2_marker = MeshInstance3D.new()
	ram_b2_marker.mesh = CylinderMesh.new()
	ram_b2_marker.mesh.height = 0.018
	ram_b2_marker.mesh.top_radius = 0.11
	ram_b2_marker.mesh.bottom_radius = 0.11
	ram_b2_marker.position = Vector3(-0.42, 1.78, -0.04)
	ram_b2_marker.rotation_degrees.x = 90
	ram_b2_marker.set_surface_override_material(0, _mat(Color("#71d99e"), 0.20))
	add_child(ram_b2_marker)

func _add_cables() -> void:
	for i in range(5):
		var cable := MeshInstance3D.new()
		cable.mesh = _tube_mesh(
			Vector3(-0.20 + i * 0.05, 0.05, 0.62),
			Vector3(-0.05 + i * 0.06, 0.18 + i * 0.015, 0.78),
			Vector3(0.18 + i * 0.05, 0.42, 0.70),
			0.022)
		cable.set_surface_override_material(0, _mat(Color("#111315"), 0.72))
		add_child(cable)

func _add_workshop_props() -> void:
	var lamp_shade := MeshInstance3D.new()
	lamp_shade.mesh = CylinderMesh.new()
	lamp_shade.mesh.height = 0.28
	lamp_shade.mesh.top_radius = 0.12
	lamp_shade.mesh.bottom_radius = 0.34
	lamp_shade.position = Vector3(-2.35, 3.05, 0.75)
	lamp_shade.rotation_degrees.z = -18
	lamp_shade.set_surface_override_material(0, _mat(Color("#d9c2a2"), 0.42))
	add_child(lamp_shade)
	var lamp_arm := MeshInstance3D.new()
	lamp_arm.mesh = CylinderMesh.new()
	lamp_arm.mesh.height = 2.15
	lamp_arm.mesh.top_radius = 0.045
	lamp_arm.mesh.bottom_radius = 0.045
	lamp_arm.position = Vector3(-2.55, 2.15, 0.75)
	lamp_arm.rotation_degrees.z = -28
	lamp_arm.set_surface_override_material(0, _mat(Color("#8b5a34"), 0.32))
	add_child(lamp_arm)
	var lamp_light := OmniLight3D.new()
	lamp_light.position = Vector3(-2.20, 2.82, 0.90)
	lamp_light.light_color = Color("#ffd09a")
	lamp_light.light_energy = 3.8
	lamp_light.omni_range = 5.8
	lamp_light.shadow_enabled = true
	add_child(lamp_light)

	var plant_pot := MeshInstance3D.new()
	plant_pot.mesh = CylinderMesh.new()
	plant_pot.mesh.height = 0.58
	plant_pot.mesh.top_radius = 0.30
	plant_pot.mesh.bottom_radius = 0.22
	plant_pot.position = Vector3(-2.65, -0.12, -1.10)
	plant_pot.set_surface_override_material(0, _mat(Color("#a97d58"), 0.72))
	add_child(plant_pot)
	for i in range(9):
		var leaf := MeshInstance3D.new()
		leaf.mesh = SphereMesh.new()
		leaf.mesh.radius = 0.16
		leaf.mesh.height = 0.58
		leaf.position = Vector3(-2.65 + cos(i * TAU / 9.0) * 0.22, 0.46 + (i % 3) * 0.12, -1.10 + sin(i * TAU / 9.0) * 0.18)
		leaf.rotation_degrees.z = 18 + i * 10
		leaf.set_surface_override_material(0, _mat(Color("#34745a"), 0.68))
		add_child(leaf)

	var tray := MeshInstance3D.new()
	tray.mesh = BoxMesh.new()
	tray.mesh.size = Vector3(1.05, 0.12, 0.58)
	tray.position = Vector3(-2.15, -0.46, 1.08)
	tray.set_surface_override_material(0, _mat(Color("#a4a6a2"), 0.55))
	add_child(tray)
	for i in range(7):
		var screw := MeshInstance3D.new()
		screw.mesh = CylinderMesh.new()
		screw.mesh.height = 0.06
		screw.mesh.top_radius = 0.055
		screw.mesh.bottom_radius = 0.055
		screw.position = Vector3(-2.40 + (i % 4) * 0.16, -0.36, 0.95 + (i / 4) * 0.16)
		screw.set_surface_override_material(0, _mat(Color("#c8c7bb"), 0.28))
		add_child(screw)

	var screwdriver := MeshInstance3D.new()
	screwdriver.mesh = CylinderMesh.new()
	screwdriver.mesh.height = 1.05
	screwdriver.mesh.top_radius = 0.075
	screwdriver.mesh.bottom_radius = 0.075
	screwdriver.position = Vector3(-1.55, -0.40, 1.62)
	screwdriver.rotation_degrees.z = 78
	screwdriver.set_surface_override_material(0, _mat(Color("#d95c32"), 0.48))
	add_child(screwdriver)
	var driver_metal := MeshInstance3D.new()
	driver_metal.mesh = CylinderMesh.new()
	driver_metal.mesh.height = 0.52
	driver_metal.mesh.top_radius = 0.025
	driver_metal.mesh.bottom_radius = 0.025
	driver_metal.position = Vector3(-1.05, -0.40, 1.62)
	driver_metal.rotation_degrees.z = 78
	driver_metal.set_surface_override_material(0, _mat(Color("#aeb4b5"), 0.20))
	add_child(driver_metal)

	for side in [-1, 1]:
		var drawer := MeshInstance3D.new()
		drawer.mesh = BoxMesh.new()
		drawer.mesh.size = Vector3(1.45, 1.15, 0.48)
		drawer.position = Vector3(side * 3.05, 0.15, -1.55)
		drawer.set_surface_override_material(0, _mat(Color("#26323a"), 0.50))
		add_child(drawer)

	var blinds := MeshInstance3D.new()
	blinds.mesh = BoxMesh.new()
	blinds.mesh.size = Vector3(7.2, 0.025, 2.4)
	blinds.position = Vector3(-2.95, 3.45, -1.95)
	blinds.rotation_degrees.z = 12
	blinds.set_surface_override_material(0, _mat(Color("#6e91a5"), 0.45))
	add_child(blinds)
	for i in range(12):
		var blind := MeshInstance3D.new()
		blind.mesh = BoxMesh.new()
		blind.mesh.size = Vector3(7.0, 0.018, 0.035)
		blind.position = Vector3(-2.95, 2.35 + i * 0.19, -1.93)
		blind.set_surface_override_material(0, _mat(Color("#9bb4c2"), 0.38))
		add_child(blind)
func _add_lead() -> void:
	lead_node = MeshInstance3D.new()
	lead_node.visible = false
	add_child(lead_node)

func _build_ui() -> void:
	ui = Control.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ui)
	var viewport_size := get_viewport().get_visible_rect().size
	var drawer_width := 320.0
	var tray_height := 128.0

	var top := PanelContainer.new()
	top.position = Vector2.ZERO
	top.size = Vector2(viewport_size.x, 56)
	top.add_theme_stylebox_override("panel", _panel_style(Color("#10161D"), Color("#394550"), 1))
	ui.add_child(top)
	status = Label.new()
	status.position = Vector2(16, 14)
	status.text = "BENCHSHIFT  |  02  After Class  |  Off • Unplugged  |  5 cr left"
	status.add_theme_font_size_override("font_size", 18)
	ui.add_child(status)

	hint = Label.new()
	hint.position = Vector2(16, 60)
	hint.text = "VGA fault: GPU appears underwired"
	hint.add_theme_color_override("font_color", Color("#ffc46b"))
	ui.add_child(hint)
	ram_tooltip = Label.new()
	ram_tooltip.text = "B2  •  Install Reed 8  ✓"
	ram_tooltip.add_theme_font_size_override("font_size", 16)
	ram_tooltip.add_theme_color_override("font_color", Color("#71D99E"))
	ram_tooltip.visible = true
	ui.add_child(ram_tooltip)

	var actions := VBoxContainer.new()
	actions.position = Vector2(viewport_size.x - drawer_width + 16, 72)
	actions.size = Vector2(drawer_width - 32, 520)
	actions.add_theme_constant_override("separation", 8)
	ui.add_child(actions)
	var actions_panel := PanelContainer.new()
	actions_panel.position = Vector2(viewport_size.x - drawer_width, 64)
	actions_panel.size = Vector2(drawer_width, 520)
	actions_panel.add_theme_stylebox_override("panel", _panel_style(Color("#1C2631"), Color("#394550"), 1))
	ui.add_child(actions_panel)
	ui.move_child(actions, ui.get_child_count() - 1)
	var objective := Label.new()
	objective.text = "Job objectives\n\n[ ]  Install 16 GB RAM\n[ ]  Arena score ≥ 60"
	objective.add_theme_font_size_override("font_size", 20)
	actions.add_child(objective)
	actions.add_child(HSeparator.new())
	var baseline := Label.new()
	baseline.name = "BaselineLabel"
	baseline.text = "Baseline\n\nMemory   8 GB\nArena      33"
	baseline.add_theme_font_size_override("font_size", 18)
	actions.add_child(baseline)
	var hint_card := PanelContainer.new()
	hint_card.add_theme_stylebox_override("panel", _panel_style(Color("#4A3720"), Color("#FFC46B"), 1))
	var hint_card_label := Label.new()
	hint_card_label.text = "⚠  Add a second stick"
	hint_card_label.add_theme_color_override("font_color", Color("#FFC46B"))
	hint_card_label.add_theme_font_size_override("font_size", 16)
	hint_card.add_child(hint_card_label)
	actions.add_child(hint_card)
	var brief := Button.new()
	brief.text = "View brief"
	brief.custom_minimum_size = Vector2(drawer_width - 32, 44)
	brief.pressed.connect(func() -> void: hint.text = "After Class: install 16 GB RAM, then reach Arena 60.")
	actions.add_child(brief)
	_add_ui_button(actions, "Open / close panel", _toggle_panel)
	_add_ui_button(actions, "Restore mains", _restore_mains)
	_add_ui_button(actions, "Run Arena", _run_arena)
	_add_ui_button(actions, "Submit job", _submit_job)
	_add_ui_button(actions, "Undo", _undo)
	_add_ui_button(actions, "Back", _back_menu)

	report_panel = PanelContainer.new()
	report_panel.position = Vector2(16, 610)
	report_panel.size = Vector2(minf(600, viewport_size.x - drawer_width - 32), 94)
	ui.add_child(report_panel)
	var report_label := Label.new()
	report_label.name = "ReportLabel"
	report_label.position = Vector2(12, 12)
	report_label.text = "No test run"
	report_panel.add_child(report_label)

	receipt_panel = PanelContainer.new()
	receipt_panel.position = Vector2((viewport_size.x - drawer_width - 480) * 0.5, 220)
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
	tray.position = Vector2(0, viewport_size.y - tray_height)
	tray.size = Vector2(viewport_size.x - drawer_width, tray_height)
	tray.add_theme_stylebox_override("panel", _panel_style(Color("#10161D"), Color("#394550"), 1))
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

func _panel_style(fill: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width)
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style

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
		"mains":!bool(session.build.get("mains", false))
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

func _set_reference_camera() -> void:
	if camera == null:
		return
	camera.position = reference_camera_position
	camera.look_at(Vector3(0, 1.05, 0), Vector3.UP)
	camera.fov = 40

func _process(delta: float) -> void:
	if camera != null and ram_b2_marker != null and ram_tooltip != null:
		var projected := camera.unproject_position(ram_b2_marker.global_position)
		var viewport_size := get_viewport().get_visible_rect().size
		ram_tooltip.position = Vector2(
			clampf(projected.x + 18, 8, viewport_size.x - 220),
			clampf(projected.y - 28, 64, viewport_size.y - 160)
		)
		ram_tooltip.visible = !bool(session.build.get("panel_closed", true))
	if session != null:
		var running := bool(session.build.get("mains", false)) and str(session.build.get("power","off")) == "on"
		for fan in fan_nodes:
			fan.rotate(Vector3.UP, delta * (3.8 if running else -1.2))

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
	panel.visible = bool(session.build.get("panel_closed", true))
	lead_node.visible = bool(session.build.get("gpu_lead_connected", false))
	var lead_mesh := ImmediateMesh.new()
	lead_node.mesh = lead_mesh
	status.text = "BENCHSHIFT  |  %s  |  %s  |  %d cr left" % [
		session.active_job.capitalize() if session.active_job != "" else mode.capitalize(),
		("On • Mains" if bool(session.build.get("mains", false)) else "Off • Unplugged"),
		5 if mode == "career" else 999
	]
	if bool(session.build.get("gpu_lead_connected", false)):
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
	elif !bool(session.build.get("panel_closed", true)):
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
