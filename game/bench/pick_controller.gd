extends Node

signal target_selected(target_id: String)

var camera: Camera3D
var ray_length := 20.0
var hovered_target := ""

func configure(new_camera: Camera3D) -> void:
	camera = new_camera

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var target := raycast(event.position)
		if target != "":
			target_selected.emit(target)
	elif event is InputEventMouseMotion:
		hovered_target = raycast(event.position)

func raycast(screen_position: Vector2) -> String:
	if camera == null:
		return ""
	var viewport := get_viewport()
	if viewport == null:
		return ""
	var origin := camera.project_ray_origin(screen_position)
	var direction := camera.project_ray_normal(screen_position)
	var space := viewport.find_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * ray_length)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var hit: Dictionary = space.intersect_ray(query)
	if hit.is_empty():
		return ""
	var collider: Variant = hit.get("collider")
	if collider is Node:
		if collider.has_meta("target_id"):
			return str(collider.get_meta("target_id"))
		var parent_node: Node = collider.get_parent() as Node
		if parent_node != null and parent_node.has_meta("target_id"):
			return str(parent_node.get_meta("target_id"))
	return ""

func cycle_targets(target_ids: Array[String]) -> String:
	if target_ids.is_empty():
		return ""
	var index := target_ids.find(hovered_target)
	return target_ids[(index + 1) % target_ids.size()]
