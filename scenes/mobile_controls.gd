# scenes/mobile_controls.gd

extends Control

signal joystick_changed(direction: Vector2)
signal camera_dragged(delta: Vector2)

@export var joystick_radius: float = 65.0
@export var knob_radius: float = 28.0
@export var camera_sensitivity: float = 0.006

var joystick_center: Vector2 = Vector2.ZERO
var knob_position: Vector2 = Vector2.ZERO

var active_joystick_touch: int = -1
var active_camera_touch: int = -1

var current_direction: Vector2 = Vector2.ZERO
var camera_last_position: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_update_layout()
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_layout()


func _update_layout() -> void:
	joystick_center = Vector2(125.0, size.y - 125.0)

	if active_joystick_touch == -1:
		knob_position = joystick_center

	queue_redraw()


func _draw() -> void:
	draw_circle(
		joystick_center,
		joystick_radius,
		Color(0.08, 0.12, 0.18, 0.45)
	)

	draw_arc(
		joystick_center,
		joystick_radius,
		0.0,
		TAU,
		64,
		Color(0.8, 0.9, 1.0, 0.65),
		3.0
	)

	var knob := knob_position if active_joystick_touch != -1 else joystick_center

	draw_circle(
		knob,
		knob_radius,
		Color(0.35, 0.65, 0.9, 0.85)
	)

	draw_arc(
		knob,
		knob_radius,
		0.0,
		TAU,
		48,
		Color(1.0, 1.0, 1.0, 0.9),
		2.0
	)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_handle_touch_start(event.position, event.index)
		else:
			_handle_touch_end(event.index)

	elif event is InputEventScreenDrag:
		_handle_touch_drag(event.position, event.index)

	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_handle_mouse_start(event.position)
			else:
				_handle_mouse_end()

	elif event is InputEventMouseMotion:
		_handle_mouse_drag(event.position)


func _handle_touch_start(position: Vector2, touch_index: int) -> void:
	if position.distance_to(joystick_center) <= joystick_radius * 1.8:
		if active_joystick_touch == -1:
			active_joystick_touch = touch_index
			_update_joystick(position)
		return

	if position.x > size.x * 0.4 and active_camera_touch == -1:
		active_camera_touch = touch_index
		camera_last_position = position


func _handle_touch_end(touch_index: int) -> void:
	if touch_index == active_joystick_touch:
		_stop_joystick()

	if touch_index == active_camera_touch:
		active_camera_touch = -1


func _handle_touch_drag(position: Vector2, touch_index: int) -> void:
	if touch_index == active_joystick_touch:
		_update_joystick(position)

	elif touch_index == active_camera_touch:
		var drag_delta := position - camera_last_position
		camera_last_position = position
		camera_dragged.emit(drag_delta * camera_sensitivity)


func _handle_mouse_start(position: Vector2) -> void:
	if position.distance_to(joystick_center) <= joystick_radius * 1.8:
		if active_joystick_touch == -1:
			active_joystick_touch = -2
			_update_joystick(position)
	else:
		active_camera_touch = -2
		camera_last_position = position


func _handle_mouse_end() -> void:
	if active_joystick_touch == -2:
		_stop_joystick()

	if active_camera_touch == -2:
		active_camera_touch = -1


func _handle_mouse_drag(position: Vector2) -> void:
	if active_joystick_touch == -2:
		_update_joystick(position)

	elif active_camera_touch == -2:
		var drag_delta := position - camera_last_position
		camera_last_position = position
		camera_dragged.emit(drag_delta * camera_sensitivity)


func _update_joystick(position: Vector2) -> void:
	var offset := position - joystick_center

	if offset.length() > joystick_radius:
		offset = offset.normalized() * joystick_radius

	knob_position = joystick_center + offset
	current_direction = offset / joystick_radius

	joystick_changed.emit(current_direction)
	queue_redraw()


func _stop_joystick() -> void:
	active_joystick_touch = -1
	current_direction = Vector2.ZERO
	knob_position = joystick_center

	joystick_changed.emit(Vector2.ZERO)
	queue_redraw()
