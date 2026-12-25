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
	_open_workshop("career")

func _open_free_build() -> void:
	_open_workshop("sandbox")

func _open_settings() -> void:
	status_label = Label.new() if status_label == null else status_label
	status_label.text = "Settings: 100% UI scale • Sound on"
	status_label.position = Vector2(56, 650)
	add_child(status_label)

func _open_workshop(mode: String) -> void:
	for child in get_children():
		child.queue_free()
	workshop = Workshop.new()
	workshop.name = "Workshop"
	workshop.mode = mode
	add_child(workshop)
