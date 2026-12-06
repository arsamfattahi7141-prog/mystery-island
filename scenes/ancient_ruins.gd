extends Node3D

var stone_material: StandardMaterial3D
var dark_stone_material: StandardMaterial3D
var moss_material: StandardMaterial3D


func _ready() -> void:
	_create_materials()
	_create_foundation()
	_create_pillars()
	_create_walls()
	_create_entrance()
	_create_ancient_symbol()


func _create_materials() -> void:
	stone_material = _make_material(Color(0.48, 0.46, 0.39))
	dark_stone_material = _make_material(Color(0.30, 0.30, 0.27))
	moss_material = _make_material(Color(0.18, 0.29, 0.16))


func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	return material


func _create_box(
	parent: Node3D,
	object_name: String,
	position: Vector3,
	box_size: Vector3,
	material: Material,
	rotation_y: float = 0.0
) -> MeshInstance3D:
	var object := MeshInstance3D.new()
	var mesh := BoxMesh.new()

	mesh.size = box_size
	object.name = object_name
	object.mesh = mesh
	object.position = position
	object.rotation.y = rotation_y
	object.material_override = material

	parent.add_child(object)
	return object


func _create_foundation() -> void:
	_create_box(
		self,
		"AncientFoundation",
		Vector3(0, 0.25, 0),
		Vector3(8, 0.5, 7),
		dark_stone_material
	)

	_create_box(
		self,
		"UpperFoundation",
		Vector3(0, 0.55, 0),
		Vector3(7.5, 0.2, 6.5),
		stone_material
	)


func _create_pillars() -> void:
	var positions := [
		Vector3(-3, 1.9, -2.5),
		Vector3(3, 1.9, -2.5),
		Vector3(-3, 1.9, 2.5),
		Vector3(3, 1.9, 2.5)
	]

	for i in range(positions.size()):
		var pillar := MeshInstance3D.new()
		var mesh := CylinderMesh.new()

		mesh.top_radius = 0.35
		mesh.bottom_radius = 0.45
		mesh.height = 3.2
		mesh.radial_segments = 8

		pillar.name = "AncientPillar_%d" % i
		pillar.mesh = mesh
		pillar.position = positions[i]
		pillar.material_override = stone_material
		add_child(pillar)

		_create_box(
			self,
			"PillarCapital_%d" % i,
			positions[i] + Vector3(0, 1.65, 0),
			Vector3(1.0, 0.25, 1.0),
			dark_stone_material
		)


func _create_walls() -> void:
	_create_box(
		self,
		"BackWall",
		Vector3(0, 1.7, -3.1),
		Vector3(6.5, 2.5, 0.35),
		stone_material
	)

	_create_box(
		self,
		"LeftWall",
		Vector3(-3.2, 1.4, 0),
		Vector3(0.35, 2.0, 5.5),
		stone_material
	)

	_create_box(
		self,
		"RightBrokenWall",
		Vector3(3.2, 1.0, 0.8),
		Vector3(0.35, 1.2, 3.0),
		stone_material,
		0.12
	)


func _create_entrance() -> void:
	_create_box(
		self,
		"EntranceTop",
		Vector3(0, 3.5, 3.0),
		Vector3(3.2, 0.45, 0.6),
		dark_stone_material
	)

	_create_box(
		self,
		"EntranceLeft",
		Vector3(-1.4, 2.0, 3.0),
		Vector3(0.4, 3.0, 0.6),
		stone_material
	)

	_create_box(
		self,
		"EntranceRight",
		Vector3(1.4, 2.0, 3.0),
		Vector3(0.4, 3.0, 0.6),
		stone_material
	)


func _create_ancient_symbol() -> void:
	var symbol := MeshInstance3D.new()
	var mesh := CylinderMesh.new()

	mesh.top_radius = 0.8
	mesh.bottom_radius = 0.8
	mesh.height = 0.12
	mesh.radial_segments = 8

	symbol.name = "AncientSymbol"
	symbol.mesh = mesh
	symbol.position = Vector3(0, 0.72, 0)
	symbol.rotation.x = PI / 2.0
	symbol.material_override = moss_material
	add_child(symbol)
