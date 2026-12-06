# scripts/player.gd

extends CharacterBody3D

@export var speed: float = 5.0
@export var acceleration: float = 12.0
@export var gravity: float = 18.0
@export var rotation_speed: float = 10.0
@export var camera_sensitivity: float = 1.0

@export var minimum_camera_pitch: float = -1.1
@export var maximum_camera_pitch: float = -0.1

@onready var camera_pivot: Node3D = $CameraPivot

var joystick_direction: Vector2 = Vector2.ZERO


func set_joystick_direction(direction: Vector2) -> void:
	joystick_direction = direction.limit_length(1.0)


func set_camera_drag(drag_delta: Vector2) -> void:
	camera_pivot.rotation.y -= drag_delta.x * camera_sensitivity

	camera_pivot.rotation.x -= drag_delta.y * camera_sensitivity

	camera_pivot.rotation.x = clamp(
		camera_pivot.rotation.x,
		minimum_camera_pitch,
		maximum_camera_pitch
	)


func _physics_process(delta: float) -> void:
	var input_dir := joystick_direction

	if input_dir.length() < 0.1:
		input_dir = Input.get_vector(
			"ui_left",
			"ui_right",
			"ui_up",
			"ui_down"
		)

	var camera_basis := camera_pivot.global_transform.basis

	var camera_right := Vector3(
		camera_basis.x.x,
		0.0,
		camera_basis.x.z
	).normalized()

	var camera_forward := Vector3(
		-camera_basis.z.x,
		0.0,
		-camera_basis.z.z
	).normalized()

	var direction := (
		camera_right * input_dir.x
		+ camera_forward * -input_dir.y
	)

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

		var target_rotation := atan2(
			-direction.x,
			-direction.z
		)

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
