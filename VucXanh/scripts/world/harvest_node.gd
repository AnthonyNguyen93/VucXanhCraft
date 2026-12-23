class_name HarvestNode
extends StaticBody3D

var uid: String
var display_name: String
var tool: String
var tier: int
var health: int
var max_health: int
var yield_items: Dictionary
var tint: Color
var _model: Node3D
var _shape: CollisionShape3D
var _rest := 0.0

func setup(id: String, label: String, kind: String, level: int, points: int, loot: Dictionary, color: Color) -> void:
	uid = id
	display_name = label
	tool = kind
	tier = level
	max_health = points
	health = points
	yield_items = loot
	tint = color
	collision_layer = 8
	collision_mask = 0
	_model = Node3D.new()
	add_child(_model)
	var size := Vector3(1.30, 0.88, 1.10)
	match tool:
		"axe":
			if yield_items.has("plant_fiber") and not yield_items.has("driftwood"):
				_build_palm()
				size = Vector3(1.75, 0.97, 1.75)
			elif uid.begins_with("salvage_"):
				_build_crate()
				size = Vector3(1.29, 0.86, 0.89)
			else:
				_build_log()
				size = Vector3(1.83, 0.68, 0.85)
		"pick":
			_build_outcrop()
		_:
			var coral := GouacheMeshes.branching_coral()
			var cluster := _mesh(coral, load("res://assets/materials/mat_coral_warm.tres"), Vector3.ZERO, Vector3.ZERO)
			cluster.scale = Vector3.ONE * 0.72
	_shape = CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	_shape.shape = box
	_shape.position.y = size.y * 0.48
	add_child(_shape)


func _mesh(mesh: Mesh, material: Material, at: Vector3, angles: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = at
	part.rotation = angles
	_model.add_child(part)
	return part


func _build_palm() -> void:
	var leaf := GouacheMeshes.build_palm_frond()
	var greens := [load("res://assets/materials/mat_foliage_green.tres"), load("res://assets/materials/mat_foliage_bright.tres")]
	for i in 7:
		var blade := _mesh(leaf, greens[i % 2], Vector3(0.0, 0.33 + i * 0.015, 0.0),
			Vector3(-0.14, i * TAU / 7.0, 0.12 + sin(i) * 0.25))
		blade.scale = Vector3(0.32 + cos(i) * 0.035, 0.72, 0.36)
	var root := GouacheMeshes.build_coastal_boulder(2)
	var crown := _mesh(root, load("res://assets/materials/mat_palm_trunk.tres"), Vector3(0.0, 0.12, 0.0), Vector3.ZERO)
	crown.scale = Vector3(0.31, 0.40, 0.30)


func _build_log() -> void:
	var bark: Material = load("res://assets/materials/mat_palm_trunk.tres")
	var endgrain: Material = load("res://assets/materials/mat_wood_warm.tres")
	var branches := SurfaceTool.new()
	branches.begin(Mesh.PRIMITIVE_TRIANGLES)
	GouacheMeshes._append_tapered_limb(branches, Vector3(-0.86, 0.23, 0.0), Vector3(0.16, 0.31, 0.05), 0.27, 0.23, 9, false)
	GouacheMeshes._append_tapered_limb(branches, Vector3(0.16, 0.31, 0.05), Vector3(0.91, 0.34, -0.06), 0.23, 0.17, 9, false)
	GouacheMeshes._append_tapered_limb(branches, Vector3(-0.34, 0.38, -0.15), Vector3(-0.53, 0.52, -0.38), 0.08, 0.031, 7, true)
	GouacheMeshes._append_tapered_limb(branches, Vector3(0.27, 0.41, 0.11), Vector3(0.43, 0.56, 0.29), 0.07, 0.026, 7, true)
	branches.generate_normals()
	_mesh(branches.commit(), bark, Vector3.ZERO, Vector3.ZERO)
	for side in [-1.0, 1.0]:
		var radius := 0.264 if side < 0.0 else 0.166
		var at := Vector3(-0.858, 0.23, 0) if side < 0.0 else Vector3(0.906, 0.34, -0.06)
		var disk := CylinderMesh.new()
		disk.top_radius = radius
		disk.bottom_radius = radius
		disk.height = 0.022
		disk.radial_segments = 9
		_mesh(disk, endgrain, at, Vector3(0, 0, PI * 0.5))
		var ring := TorusMesh.new()
		ring.inner_radius = radius * 0.61
		ring.outer_radius = radius * 0.66
		ring.rings = 9
		ring.ring_segments = 5
		_mesh(ring, bark, at + Vector3(side * 0.015, 0.0, 0.0), Vector3(0, 0, PI * 0.5))


func _build_crate() -> void:
	var wood: Material = load("res://assets/materials/mat_wood_planks.tres")
	var trim: Material = load("res://assets/materials/mat_wood_dark.tres")
	var chest := BoxMesh.new()
	chest.size = Vector3(1.24, 0.62, 0.80)
	_mesh(chest, wood, Vector3(0, 0.33, 0), Vector3(0.10, 0, -0.09))
	for x in [-0.37, 0.39]:
		var band := BoxMesh.new()
		band.size = Vector3(0.11, 0.64, 0.83)
		_mesh(band, trim, Vector3(x, 0.33, 0), Vector3(0.10, 0, -0.09))
	var broken := BoxMesh.new()
	broken.size = Vector3(0.85, 0.065, 0.16)
	_mesh(broken, trim, Vector3(0.16, 0.56, 0.30), Vector3(0.04, -0.35, 0.25))


func _build_outcrop() -> void:
	var ore := not yield_items.has("stone")
	var stonemat := (load("res://assets/materials/mat_coastal_stone.tres") as ShaderMaterial).duplicate() as ShaderMaterial
	stonemat.set_shader_parameter("lit_color", Color("#9F9B8A").lerp(tint, 0.46))
	stonemat.set_shader_parameter("shadow_color", Color("#545B54").lerp(tint.darkened(0.37), 0.36))
	var stone := GouacheMeshes.build_coastal_boulder(absi(uid.hash()) % 3 + 1)
	var slab := _mesh(stone, stonemat, Vector3(-0.10, 0.10, 0.0), Vector3(0, -0.46, 0.0))
	slab.scale = Vector3(0.56, 0.67, 0.61)
	if not ore:
		return
	var vein := stonemat.duplicate() as ShaderMaterial
	vein.set_shader_parameter("lit_color", tint.lightened(0.25))
	vein.set_shader_parameter("shadow_color", tint.darkened(0.26))
	if tier >= 2:
		vein.set_shader_parameter("emission_color", tint)
		vein.set_shader_parameter("emission_strength", 0.23)
	for i in 5:
		var seam := _mesh(stone, vein, Vector3(-0.28 + 0.14 * i, 0.43 - 0.031 * i, 0.15 + 0.045 * i), Vector3(0.22, -0.46, 0.32))
		seam.scale = Vector3(0.11, 0.12, 0.11)


func required_tool() -> String:
	match tool:
		"axe": return "Rìu sắt [7]" if tier == 2 else "Rìu [7]"
		"pick": return "Cuốc hợp kim [8]" if tier == 2 else "Cuốc [8]"
		_: return "Dao lặn [0]"


func strike(power: int, bag: InventoryContainer, impact: Vector3) -> Dictionary:
	if health <= 0 or power <= 0:
		return {"ok": false, "reason": "Cần %s." % required_tool()}
	if health <= power:
		var trial := bag.copy()
		for item_id: String in yield_items:
			var result := trial.add_item(item_id, yield_items[item_id])
			if not result["ok"]:
				return result
		bag.from_array(trial.to_array())
	set_health(maxi(0, health - power))
	impact_chips(impact)
	if health == 0:
		_rest = 180.0 if tier == 1 else 420.0
	return {"ok": true, "done": health == 0}


func impact_chips(impact: Vector3) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint.lightened(0.28)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.08, 0.05, 0.06)
	for i in 6:
		var chip := MeshInstance3D.new()
		chip.mesh = mesh
		chip.material_override = material
		get_parent().add_child(chip)
		chip.global_position = impact
		var angle := float(i) * TAU / 6.0
		var tween := chip.create_tween().set_parallel()
		tween.tween_property(chip, "global_position", impact + Vector3(cos(angle) * 0.44, 0.28 - float(i) * 0.06, sin(angle) * 0.44), 0.32)
		tween.tween_property(chip, "scale", Vector3.ZERO, 0.32)
		tween.chain().tween_callback(chip.queue_free)


func set_health(points: int) -> void:
	health = clampi(points, 0, max_health)
	visible = health > 0
	collision_layer = 8 if visible else 0
	if health == 0:
		_rest = 180.0 if tier == 1 else 420.0


func step(delta: float) -> void:
	if health != 0:
		return
	_rest -= delta
	if _rest <= 0.0:
		set_health(max_health)
