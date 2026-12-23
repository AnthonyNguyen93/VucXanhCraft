class_name PickupItem
extends StaticBody3D

## World interactable pickup or landmark fixture (Freshwater Spring, Signal Tower, Rescue Boat crates, resources).
## Uses collision_layer = 8 (raycast-only) for small items, or 1 | 8 for solid landmarks like Signal Tower.

var interact_kind: String = "item" # "item" | "spring" | "signal_tower"
var item_id: String = "driftwood"
var qty: int = 1
var uid: String = ""
var display_name: String = ""
var renewable_respawn_s: float = -1.0
var _respawn_timer: float = 0.0
var _available: bool = true
var tower_repaired: bool = false
var _beacon_mat: ShaderMaterial
var _lighthouse_beam: Node3D
var _lighthouse_beam_mats: Array[StandardMaterial3D] = []
var _highlight: MeshInstance3D


func configure_pickup(p_uid: String, p_item_id: String, p_qty: int = 1, p_respawn_s: float = -1.0) -> void:
	interact_kind = "item"
	uid = p_uid
	item_id = p_item_id
	qty = p_qty
	renewable_respawn_s = p_respawn_s
	display_name = String(GameConfig.ITEMS.get(item_id, {}).get("name", item_id))
	collision_layer = 8
	collision_mask = 0
	_build_item_visual()


func configure_fixture(p_uid: String, title: String, size: Vector3) -> void:
	interact_kind = "fixture"
	uid = p_uid
	display_name = title
	collision_layer = 8
	collision_mask = 0
	var hitbox := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	hitbox.shape = shape
	add_child(hitbox)


func set_targeted(targeted: bool) -> void:
	if interact_kind != "item":
		return
	if _highlight == null and targeted:
		_highlight = MeshInstance3D.new()
		var ring := TorusMesh.new()
		ring.inner_radius = 0.41
		ring.outer_radius = 0.46
		ring.rings = 16
		ring.ring_segments = 8
		_highlight.mesh = ring
		_highlight.position.y = -0.16
		var rim := StandardMaterial3D.new()
		rim.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		rim.albedo_color = Color("#99E7CF")
		_highlight.material_override = rim
		_highlight.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_highlight)
	if _highlight != null:
		_highlight.visible = targeted and _available


func configure_spring() -> void:
	interact_kind = "spring"
	uid = "freshwater_spring"
	display_name = "Suối nước ngọt"
	collision_layer = 1 | 8
	collision_mask = 0
	_build_spring_visual()


func configure_signal_tower(p_repaired: bool = false) -> void:
	interact_kind = "signal_tower"
	uid = "signal_tower"
	tower_repaired = p_repaired
	display_name = "Trạm phát tín hiệu"
	collision_layer = 1 | 8
	collision_mask = 0
	_build_tower_visual()


func set_tower_repaired(repaired: bool) -> void:
	tower_repaired = repaired
	if _beacon_mat != null:
		_beacon_mat.set_shader_parameter("emission_color", Color("#76F2D4") if repaired else Color("#FFD888"))
		_beacon_mat.set_shader_parameter("emission_strength", 2.4 if repaired else 1.1)
	for beam_mat in _lighthouse_beam_mats:
		var beam_color := beam_mat.albedo_color
		beam_color.a = 0.30 if repaired else 0.16
		beam_mat.albedo_color = beam_color


func _process(delta: float) -> void:
	# Dot 9: lighthouse lamp sweeps like the cover art, repaired or not;
	# repairing the tower makes the beam brighter (see set_tower_repaired).
	if _lighthouse_beam != null:
		_lighthouse_beam.rotation.y += delta * 0.45


func is_available() -> bool:
	return _available


func mark_collected() -> void:
	_available = false
	if interact_kind == "fixture":
		return
	set_targeted(false)
	visible = false
	collision_layer = 0
	if renewable_respawn_s > 0.0:
		_respawn_timer = renewable_respawn_s


func step_simulation(dt: float) -> void:
	if _available or renewable_respawn_s <= 0.0:
		return
	_respawn_timer -= dt
	if _respawn_timer <= 0.0:
		_available = true
		visible = true
		collision_layer = 8


func get_prompt_text() -> String:
	match interact_kind:
		"spring":
			return "[E] Uống nước suối mát"
		"fixture":
			return "[E] Kiểm tra %s" % display_name
		"signal_tower":
			if tower_repaired:
				return "Trạm phát tín hiệu đang hoạt động"
			return "[E] Gắn Lõi tín hiệu & Sửa trạm"
		_:
			return "[E] Nhặt %s%s" % [display_name, (" x%d" % qty) if qty > 1 else ""]


func _build_item_visual() -> void:
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 0.42
	col.shape = sph
	add_child(col)

	var mi := MeshInstance3D.new()
	var mat := load("res://assets/materials/mat_wood_warm.tres")
	match item_id:
		"driftwood":
			var cm := CylinderMesh.new()
			cm.top_radius = 0.08
			cm.bottom_radius = 0.11
			cm.height = 0.85
			mi.mesh = cm
			mi.rotation_degrees = Vector3(0.0, 25.0, 90.0)
			_add_prop_box(Vector3(0.12, 0.065, -0.045), Vector3(0.29, 0.075, 0.065), "mat_wood_dark", -35.0)
		"stone":
			mi.mesh = load("res://assets/models/boulder_a.tres")
			mi.scale = Vector3(0.28, 0.25, 0.26)
			mat = load("res://assets/materials/mat_coastal_stone.tres")
			var pebble := MeshInstance3D.new()
			pebble.mesh = load("res://assets/models/boulder_b.tres")
			pebble.material_override = mat
			pebble.scale = Vector3(0.14, 0.12, 0.17)
			pebble.position = Vector3(0.21, -0.03, 0.12)
			add_child(pebble)
		"plant_fiber":
			mi.mesh = load("res://assets/models/leaf_cluster.tres")
			mi.scale = Vector3(0.32, 0.28, 0.32)
			mat = load("res://assets/materials/mat_foliage_bright.tres")
		"coconut":
			var s := SphereMesh.new()
			s.radius = 0.19
			s.height = 0.36
			s.radial_segments = 9
			s.rings = 4
			mi.mesh = s
			mi.scale = Vector3(0.91, 1.08, 0.93)
			mat = load("res://assets/materials/mat_foliage_green.tres")
			_add_prop_box(Vector3(0.0, 0.17, 0.0), Vector3(0.095, 0.055, 0.095), "mat_wood_warm")
		"raw_fish":
			mi.mesh = GouacheMeshes.reef_fish()
			mi.scale = Vector3(1.15, 1.15, 1.15)
			mat = null
		"copper_scrap":
			var b := BoxMesh.new()
			b.size = Vector3(0.42, 0.09, 0.32)
			mi.mesh = b
			mi.rotation.y = 0.35
			mat = load("res://assets/materials/mat_coral_orange.tres")
			_add_prop_box(Vector3(0.07, 0.075, 0.02), Vector3(0.40, 0.055, 0.12), "mat_wreck_trim", 18.0)
		"rubber":
			var t := TorusMesh.new()
			t.inner_radius = 0.12
			t.outer_radius = 0.26
			mi.mesh = t
			mat = load("res://assets/materials/mat_uw_rock_far.tres")
		"clean_water":
			var bottle := CylinderMesh.new()
			bottle.top_radius = 0.095
			bottle.bottom_radius = 0.13
			bottle.height = 0.50
			bottle.radial_segments = 10
			mi.mesh = bottle
			mat = load("res://assets/materials/mat_barrel_teal.tres")
			_add_prop_box(Vector3(0, 0.29, 0), Vector3(0.15, 0.10, 0.15), "mat_coral_orange")
			_add_prop_box(Vector3.ZERO, Vector3(0.21, 0.13, 0.21), "mat_canvas_cream")
		"battery":
			var cell := BoxMesh.new()
			cell.size = Vector3(0.42, 0.54, 0.30)
			mi.mesh = cell
			mat = load("res://assets/materials/mat_barrel_teal.tres")
			for side in [-1.0, 1.0]:
				_add_prop_box(Vector3(0.12 * side, 0.31, 0), Vector3(0.09, 0.10, 0.12), "mat_fish_silver")
				_add_prop_box(Vector3(0, 0.21 * side, 0), Vector3(0.46, 0.055, 0.34), "mat_lantern_warm")
		"components":
			var board := BoxMesh.new()
			board.size = Vector3(0.61, 0.16, 0.43)
			mi.mesh = board
			mat = load("res://assets/materials/mat_wreck_bay_frame.tres")
			_add_prop_box(Vector3(-0.12, 0.12, 0), Vector3(0.20, 0.09, 0.23), "mat_barrel_teal")
			for i in 3:
				_add_prop_box(Vector3(0.15, 0.12, (i - 1) * 0.13), Vector3(0.15, 0.08, 0.055), "mat_lantern_warm")
		"quartz_crystal", "deep_crystal":
			var p := CylinderMesh.new()
			p.top_radius = 0.02
			p.bottom_radius = 0.16
			p.height = 0.66 if item_id == "deep_crystal" else 0.48
			p.radial_segments = 6
			mi.mesh = p
			mat = load("res://assets/materials/mat_jelly_glow.tres")
			for side in [-1.0, 1.0]:
				var shard := MeshInstance3D.new()
				shard.mesh = p
				shard.material_override = load("res://assets/materials/mat_lantern_warm.tres") if item_id == "deep_crystal" else load("res://assets/materials/mat_uw_rock_mid.tres")
				shard.scale = Vector3(0.61, 0.65, 0.61)
				shard.position = Vector3(side * 0.11, -0.10, 0.02)
				shard.rotation.z = side * -0.36
				add_child(shard)
		"coral_sample":
			mi.mesh = GouacheMeshes.branching_coral()
			mi.scale = Vector3(0.42, 0.42, 0.42)
			mat = load("res://assets/materials/mat_coral_orange.tres")
		"cutter_module", "signal_core":
			var c := BoxMesh.new()
			c.size = Vector3(0.57, 0.26, 0.38)
			mi.mesh = c
			mat = load("res://assets/materials/mat_wreck_trim.tres")
			var indicator := "mat_jelly_glow" if item_id == "signal_core" else "mat_lantern_warm"
			_add_prop_box(Vector3(0.0, 0.16, 0.0), Vector3(0.26, 0.07, 0.19), indicator)
			for side in [-1.0, 1.0]:
				_add_prop_box(Vector3(side * 0.23, 0.10, 0.0), Vector3(0.075, 0.13, 0.40), "mat_wood_warm")
	mi.material_override = mat
	add_child(mi)


func _add_prop_box(at: Vector3, dimensions: Vector3, material_name: String, heading: float = 0.0) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.rotation_degrees.y = heading
	part.material_override = load("res://assets/materials/%s.tres" % material_name)
	add_child(part)


func _build_spring_visual() -> void:
	var mat_stone := load("res://assets/materials/mat_coastal_stone.tres")
	var mat_pool := load("res://assets/materials/mat_barrel_teal.tres")
	var rock := MeshInstance3D.new()
	rock.mesh = load("res://assets/models/boulder_b.tres")
	rock.scale = Vector3(1.1, 0.65, 1.0)
	rock.material_override = mat_stone
	add_child(rock)
	var pool := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.92
	cm.bottom_radius = 0.95
	cm.height = 0.14
	pool.mesh = cm
	pool.position = Vector3(0.4, 0.08, 0.2)
	pool.material_override = mat_pool
	add_child(pool)
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.8, 0.9, 1.8)
	col.shape = bs
	col.position = Vector3(0.0, 0.45, 0.0)
	add_child(col)


func _build_tower_visual() -> void:
	# Dot 9 (cover art): the signal tower IS the red/white lighthouse on the
	# west hill - striped tapered body, gallery, lamp room, red roof and a
	# sweeping beam, instead of the old thin mast with an orb that nobody
	# recognised from the beach. Interact shape/quest behaviour unchanged.
	display_name = "Hải đăng tín hiệu"
	var mat_red := StandardMaterial3D.new()
	mat_red.albedo_color = Color("#C93A32")
	mat_red.roughness = 0.72
	var mat_white := StandardMaterial3D.new()
	mat_white.albedo_color = Color("#F7F1E3")
	mat_white.roughness = 0.78
	var mat_dark := StandardMaterial3D.new()
	mat_dark.albedo_color = Color("#2E3B45")
	mat_dark.roughness = 0.85
	var mat_stone := load("res://assets/materials/mat_coastal_stone.tres")

	var base := MeshInstance3D.new()
	base.name = "LighthouseStoneBase"
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 1.35
	base_mesh.bottom_radius = 1.65
	base_mesh.height = 0.55
	base_mesh.radial_segments = 14
	base.mesh = base_mesh
	base.position = Vector3(0.0, 0.27, 0.0)
	base.material_override = mat_stone
	add_child(base)

	# Five alternating red/white bands, tapering like the cover lighthouse.
	var band_h := 1.02
	for i in 5:
		var band := MeshInstance3D.new()
		band.name = "LighthouseStripe%d" % i
		var band_mesh := CylinderMesh.new()
		band_mesh.bottom_radius = lerpf(1.02, 0.68, float(i) / 5.0)
		band_mesh.top_radius = lerpf(1.02, 0.68, float(i + 1) / 5.0)
		band_mesh.height = band_h
		band_mesh.radial_segments = 16
		band.mesh = band_mesh
		band.position = Vector3(0.0, 0.55 + band_h * (float(i) + 0.5), 0.0)
		band.material_override = mat_white if i % 2 == 0 else mat_red
		add_child(band)

	# Door facing the beach path + two small dark windows up the body.
	_add_prop_box(Vector3(0.92, 1.05, 0.0), Vector3(0.16, 1.15, 0.58), "mat_wood_dark")
	for wy in [2.55, 4.15]:
		_add_prop_box(Vector3(0.80 - (wy - 2.55) * 0.07, wy, 0.0), Vector3(0.14, 0.52, 0.40), "mat_wreck_bay_dark")

	var gallery := MeshInstance3D.new()
	gallery.name = "LighthouseGallery"
	var gallery_mesh := CylinderMesh.new()
	gallery_mesh.top_radius = 0.98
	gallery_mesh.bottom_radius = 0.88
	gallery_mesh.height = 0.22
	gallery_mesh.radial_segments = 16
	gallery.mesh = gallery_mesh
	gallery.position = Vector3(0.0, 5.76, 0.0)
	gallery.material_override = mat_dark
	add_child(gallery)
	for i in 10:
		var rail_angle := float(i) * TAU / 10.0
		_add_prop_box(Vector3(cos(rail_angle) * 0.92, 6.08, sin(rail_angle) * 0.92),
			Vector3(0.06, 0.42, 0.06), "mat_wreck_trim")

	var sh := load("res://assets/shaders/gouache_surface.gdshader")
	_beacon_mat = ShaderMaterial.new()
	_beacon_mat.shader = sh
	_beacon_mat.set_shader_parameter("lit_color", Color("#FFD888"))
	_beacon_mat.set_shader_parameter("shadow_color", Color("#8F4636"))
	_beacon_mat.set_shader_parameter("grain_tex", load("res://assets/textures/painterly_grain.png"))
	var lamp := MeshInstance3D.new()
	lamp.name = "LighthouseLamp"
	var lamp_mesh := CylinderMesh.new()
	lamp_mesh.top_radius = 0.52
	lamp_mesh.bottom_radius = 0.52
	lamp_mesh.height = 0.78
	lamp_mesh.radial_segments = 12
	lamp.mesh = lamp_mesh
	lamp.position = Vector3(0.0, 6.28, 0.0)
	lamp.material_override = _beacon_mat
	add_child(lamp)
	for i in 6:
		var mullion_angle := float(i) * TAU / 6.0
		_add_prop_box(Vector3(cos(mullion_angle) * 0.54, 6.28, sin(mullion_angle) * 0.54),
			Vector3(0.07, 0.82, 0.07), "mat_wreck_trim")

	var roof := MeshInstance3D.new()
	roof.name = "LighthouseRoof"
	var roof_mesh := CylinderMesh.new()
	roof_mesh.top_radius = 0.06
	roof_mesh.bottom_radius = 0.86
	roof_mesh.height = 0.78
	roof_mesh.radial_segments = 14
	roof.mesh = roof_mesh
	roof.position = Vector3(0.0, 7.06, 0.0)
	roof.material_override = mat_red
	add_child(roof)

	# Two opposite translucent beam cones sweeping from the lamp room.
	_lighthouse_beam = Node3D.new()
	_lighthouse_beam.name = "LighthouseBeam"
	_lighthouse_beam.position = Vector3(0.0, 6.28, 0.0)
	add_child(_lighthouse_beam)
	for side_index in 2:
		var side := -1.0 if side_index == 0 else 1.0
		var beam_mat := StandardMaterial3D.new()
		beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		beam_mat.albedo_color = Color(1.0, 0.88, 0.55, 0.16)
		beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		beam_mat.no_depth_test = false
		_lighthouse_beam_mats.append(beam_mat)
		var cone := MeshInstance3D.new()
		cone.name = "LighthouseBeamCone%d" % side_index
		var cone_mesh := CylinderMesh.new()
		cone_mesh.top_radius = 0.16
		cone_mesh.bottom_radius = 2.1
		cone_mesh.height = 17.0
		cone_mesh.radial_segments = 12
		cone.mesh = cone_mesh
		cone.position = Vector3(side * 8.5, -0.55, 0.0)
		cone.rotation_degrees = Vector3(0.0, 0.0, side * 93.5)
		cone.material_override = beam_mat
		cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_lighthouse_beam.add_child(cone)
	set_tower_repaired(tower_repaired)

	var col := CollisionShape3D.new()
	var bcol := BoxShape3D.new()
	bcol.size = Vector3(2.3, 7.4, 2.3)
	col.shape = bcol
	col.position = Vector3(0.0, 3.7, 0.0)
	add_child(col)
