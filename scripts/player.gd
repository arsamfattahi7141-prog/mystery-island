extends CharacterBody3D

@export var speed: float = 5.0
@export var acceleration: float = 12.0
@export var gravity: float = 18.0
@export var rotation_speed: float = 10.0

var joystick_direction: Vector2 = Vector2.ZERO


func set_joystick_direction(direction: Vector2) -> void:
    joystick_direction = direction.limit_length(1.0)


func _physics_process(delta: float) -> void:
    var input_dir := joystick_direction

    if input_dir.length() < 0.1:
        input_dir = Input.get_vector(
            "ui_left",
            "ui_right",
            "ui_up",
            "ui_down"
        )

    var direction := Vector3(input_dir.x, 0.0, input_dir.y)

    if direction.length() > 0.1:
        direction = direction.normalized()

        velocity.x = move_toward(
            velocity.x,
            direction.x * speed,
            acceleration * delta
        )

        velocity.z = move_toward(
            velocity.z,
            direction.z * speed,
            acceleration * delta
        )

        var target_rotation := atan2(-direction.x, -direction.z)

        rotation.y = lerp_angle(
            rotation.y,
            target_rotation,
            rotation_speed * delta
        )
    else:
        velocity.x = move_toward(
            velocity.x,
            0.0,
            acceleration * delta
        )

        velocity.z = move_toward(
            velocity.z,
            0.0,
            acceleration * delta
        )

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0

    move_and_slide()
