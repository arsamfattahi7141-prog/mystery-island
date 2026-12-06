extends Node3D

const PLAYER_PATH = "res://scenes/player.tscn"
const CONTROLS_SCRIPT = "res://scenes/mobile_controls.gd"

var player: CharacterBody3D


func _ready() -> void:
	player = get_node("Player")

	var canvas := CanvasLayer.new()
	canvas.name = "MobileControls"
	add_child(canvas)

	var controls := Control.new()
	controls.name = "Joystick"
	controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	controls.set_script(load(CONTROLS_SCRIPT))
	canvas.add_child(controls)

	controls.joystick_changed.connect(
		player.set_joystick_direction
	)
