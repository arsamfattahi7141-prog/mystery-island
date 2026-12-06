extends Node3D

const CONTROLS_SCRIPT := "res://scenes/mobile_controls.gd"

var player: CharacterBody3D


func _ready() -> void:
	player = get_node_or_null("Player") as CharacterBody3D

	if player == null:
		push_error("HENGAM: Player node not found.")
		return

	var controls_script := load(CONTROLS_SCRIPT) as Script

	if controls_script == null:
		push_error("HENGAM: Mobile controls script not found.")
		return

	var canvas := CanvasLayer.new()
	canvas.name = "MobileControls"
	canvas.layer = 10
	add_child(canvas)

	var controls := Control.new()
	controls.name = "Joystick"
	controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	controls.set_script(controls_script)
	canvas.add_child(controls)

	if not controls.has_signal("joystick_changed"):
		push_error("HENGAM: Joystick signal not found.")
		return

	if not controls.has_signal("camera_dragged"):
		push_error("HENGAM: Camera signal not found.")
		return

	controls.connect(
		"joystick_changed",
		Callable(player, "set_joystick_direction")
	)

	controls.connect(
		"camera_dragged",
		Callable(player, "set_camera_drag")
	)
