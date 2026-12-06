extends Control

signal joystick_changed(direction: Vector2)

@export var joystick_radius: float = 65.0
@export var knob_radius: float = 28.0

var joystick_center: Vector2 = Vector2.ZERO
var knob_position: Vector2 = Vector2.ZERO
var is_active: bool = false
var active_touch_index: int = -1
var current_direction: Vector2 = Vector2.ZERO


func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    _update_layout()
    queue_redraw()


func _notification(what: int) -> void:
    if what == NOTIFICATION_RESIZED:
        _update_layout()


func _update_layout() -> void:
    joystick_center = Vector2(125.0, size.y - 125.0)

    if not is_active:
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

    var knob := knob_position if is_active else joystick_center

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
            _start_joystick(event.position, event.index)
        elif event.index == active_touch_index:
            _stop_joystick()

    elif event is InputEventScreenDrag:
        if event.index == active_touch_index:
            _update_joystick(event.position)

    elif event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_LEFT:
            if event.pressed:
                _start_joystick(event.position, -2)
            elif active_touch_index == -2:
                _stop_joystick()

    elif event is InputEventMouseMotion:
        if active_touch_index == -2:
            _update_joystick(event.position)


func _start_joystick(position: Vector2, touch_index: int) -> void:
    if active_touch_index != -1:
        return

    if position.distance_to(joystick_center) > joystick_radius * 1.8:
        return

    active_touch_index = touch_index
    is_active = true
    _update_joystick(position)


func _update_joystick(position: Vector2) -> void:
    var offset := position - joystick_center

    if offset.length() > joystick_radius:
        offset = offset.normalized() * joystick_radius

    knob_position = joystick_center + offset
    current_direction = offset / joystick_radius

    joystick_changed.emit(current_direction)
    queue_redraw()


func _stop_joystick() -> void:
    active_touch_index = -1
    is_active = false
    current_direction = Vector2.ZERO
    knob_position = joystick_center

    joystick_changed.emit(Vector2.ZERO)
    queue_redraw()
