
extends Node3D

@export var island_radius: float = 15.0
@export var palm_count: int = 18
@export var rock_count: int = 24
@export var grass_count: int = 65

var rng := RandomNumberGenerator.new()

var sand_material: StandardMaterial3D
var grass_material: StandardMaterial3D
var trunk_material: StandardMaterial3D
var leaf_material: StandardMaterial3D
var rock_material: StandardMaterial3D


func _ready() -> void:
	rng.randomize()
	_create_materials()
	_create_beach()
	_create_grass()
	_create_palms()
	_create_rocks()


func _create_materials() -> void:
	sand_material = _material(Color(0.82, 0.69, 0.45))
	grass_material = _material(Color(0.20, 0.42, 0.16))
	trunk_material = _material(Color(0.34, 0.20, 0.10))
	leaf_material = _material(Color(0.08, 0.34, 0.13))
	rock_material = _material(Color(0.35, 0.37, 0.36))


func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	return mat


func _create_beach() -> void:
	# سطح شن دایره‌ای و تخت؛ بالای آن با برخورد زمین هماهنگ است.
	var beach := MeshInstance3D.new()
	var beach_mesh := CylinderMesh.new()
	beach_mesh.top_radius = 17.5
	beach_mesh.bottom_radius = 17.5
	beach_mesh.height = 0.9
	beach_mesh.radial_segments = 64
	beach.mesh = beach_mesh
	beach.position.y = -0.2
	beach.material_override = sand_material
	add_child(beach)

	# لایه چمن نازک روی شن؛ سطح بالایی دقیقاً در ارتفاع 0.25 قرار می‌گیرد.
	var center_grass := MeshInstance3D.new()
	var grass_mesh := CylinderMesh.new()
	grass_mesh.top_radius = 14.5
	grass_mesh.bottom_radius = 14.5
	grass_mesh.height = 0.05
	grass_mesh.radial_segments = 64
	center_grass.mesh = grass_mesh
	center_grass.position.y = 0.225
	center_grass.material_override = grass_material
	add_child(center_grass)


func _create_grass() -> void:
	for i in range(grass_count):
		var random_pos := _random_position(12.5)

		var patch := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.35
		mesh.height = 0.25
		mesh.radial_segments = 8
		mesh.rings = 4

		patch.mesh = mesh
		patch.position = Vector3(random_pos.x, 0.36, random_pos.y)
		patch.scale = Vector3(
			rng.randf_range(0.7, 1.8),
			1.0,
			rng.randf_range(0.7, 1.8)
		)
		patch.material_override = grass_material
		add_child(patch)


func _create_palms() -> void:
	for i in range(palm_count):
		var random_pos := _random_position(12.0)
		_create_palm(Vector3(random_pos.x, 0.25, random_pos.y))


func _create_palm(position: Vector3) -> void:
	var tree := StaticBody3D.new()
	tree.position = position
	tree.rotation.y = rng.randf_range(0.0, TAU)
	tree.collision_layer = 1
	tree.collision_mask = 1
	add_child(tree)

	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.16
	trunk_mesh.bottom_radius = 0.27
	trunk_mesh.height = 3.8
	trunk_mesh.radial_segments = 10

	trunk.mesh = trunk_mesh
	trunk.position.y = 1.9
	trunk.rotation.z = rng.randf_range(-0.08, 0.08)
	trunk.material_override = trunk_material
	tree.add_child(trunk)

	var trunk_collision := CollisionShape3D.new()
	var trunk_shape := CylinderShape3D.new()
	trunk_shape.radius = 0.27
	trunk_shape.height = 3.8
	trunk_collision.shape = trunk_shape
	trunk_collision.position.y = 1.9
	tree.add_child(trunk_collision)

	for i in range(7):
		var leaf := MeshInstance3D.new()
		var leaf_mesh := SphereMesh.new()
		leaf_mesh.radius = 1.0
		leaf_mesh.height = 0.35
		leaf_mesh.radial_segments = 12
		leaf_mesh.rings = 6

		leaf.mesh = leaf_mesh
		leaf.position = Vector3(0, 3.8, 0)
		leaf.rotation.y = float(i) * TAU / 7.0
		leaf.rotation.z = rng.randf_range(-0.35, 0.35)
		leaf.scale = Vector3(1.7, 0.45, 0.38)
		leaf.material_override = leaf_material
		tree.add_child(leaf)

	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 0.32
	crown_mesh.height = 0.5
	crown.mesh = crown_mesh
	crown.position.y = 3.8
	crown.material_override = leaf_material
	tree.add_child(crown)


func _create_rocks() -> void:
	for i in range(rock_count):
		var random_pos := _random_position(14.0)

		var rock_body := StaticBody3D.new()
		rock_body.position = Vector3(random_pos.x, 0.25, random_pos.y)
		rock_body.rotation.y = rng.randf_range(0.0, TAU)
		rock_body.collision_layer = 1
		rock_body.collision_mask = 1
		add_child(rock_body)

		var rock_scale := Vector3(
			rng.randf_range(0.3, 1.0),
			rng.randf_range(0.35, 0.8),
			rng.randf_range(0.3, 0.9)
		)

		var rock := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 1.0
		mesh.height = 1.5
		mesh.radial_segments = 12
		mesh.rings = 8

		rock.mesh = mesh
		rock.scale = rock_scale
		rock.material_override = rock_material
		rock_body.add_child(rock)

		var rock_collision := CollisionShape3D.new()
		var rock_shape := SphereShape3D.new()
		rock_shape.radius = 0.75
		rock_collision.shape = rock_shape
		rock_collision.scale = rock_scale
		rock_body.add_child(rock_collision)


func _random_position(max_radius: float) -> Vector2:
	var angle := rng.randf_range(0.0, TAU)
	var distance := sqrt(rng.randf()) * max_radius

	return Vector2(
		cos(angle) * distance,
		sin(angle) * distance
	)
