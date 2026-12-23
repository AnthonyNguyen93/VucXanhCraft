class_name PlacedPiece
extends StaticBody3D

## Modular building block or functional station placed by the player.
## Collision layers: bit 1 (solid world collision) + bit 8 (look raycast target for interact/dismantle/relocate).

signal interacted(piece: PlacedPiece)

var piece_id: String = "foundation"
var uid: String = ""
var grid_yaw_deg: float = 0.0
var _preview_material: Material

# Functional station runtime state (persisted via SaveManager)
var water_stored: int = 0
var water_progress: float = 0.0


func get_piece_id() -> String:
	return piece_id


func configure(p_piece_id: String, p_uid: String = "", p_water_stored: int = 0, p_water_progress: float = 0.0) -> void:
	piece_id = p_piece_id
	uid = p_uid if not p_uid.is_empty() else "%s_%d" % [piece_id, randi()]
	water_stored = p_water_stored
	water_progress = p_water_progress
	collision_layer = 1 | 8
	collision_mask = 0
	for c in get_children():
		c.queue_free()
	_build_visual_and_collision()


func configure_preview(id: String, material: Material) -> void:
	piece_id = id
	_preview_material = material
	collision_layer = 0
	collision_mask = 0
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_build_visual_and_collision()
	for child in get_children():
		if child is MeshInstance3D:
			child.material_override = material
			child.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else:
			# Ramp shapes and station lights belong only to placed pieces.
			remove_child(child)
			child.queue_free()


func is_station() -> bool:
	return String(GameConfig.BUILD_PIECES.get(piece_id, {}).get("category", "")) == "station"


func get_prompt_text() -> String:
	match piece_id:
		"chest":
			if uid == "starter_chest":
				return "[E] Mở Rương đồ  ·  [V] Dời"
			return "[E] Mở Rương đồ  ·  [V] Dời  [X] Tháo"
		"large_chest":
			return "[E] Mở Kho đồ lớn  ·  [V] Dời  [X] Tháo"
		"research":
			return "[E] Xem bản vẽ tại Bàn nghiên cứu · [V] Dời  [X] Tháo"
		"fish_trap":
			return "[E] Kiểm tra bẫy cá (%d/3) · [V] Dời  [X] Tháo" % water_stored
		"hammock":
			return "[E] / [N] Nghỉ tại Võng · [V] Dời  [X] Tháo"
		"campfire":
			return "[E] Dùng Bếp lửa  ·  [V] Dời  [X] Tháo"
		"workbench":
			return "[E] Mở Bàn chế tạo  ·  [V] Dời  [X] Tháo"
		"water_collector":
			if water_stored > 0:
				return "[E] Lấy Nước sạch (%d/%d)  ·  [V] Dời  [X] Tháo" % [water_stored, GameConfig.COLLECTOR_MAX_BOTTLES]
			return "Bồn đang hứng nước (%d%%)  ·  [V] Dời  [X] Tháo" % roundi(water_progress / GameConfig.COLLECTOR_BOTTLE_INTERVAL_SECONDS * 100.0)
		"air_pump":
			return "[E] Bơm đầy bình khí O2  ·  [V] Dời  [X] Tháo"
		_:
			var pname := String(GameConfig.BUILD_PIECES.get(piece_id, {}).get("name", piece_id))
			return "%s  ·  [V] Dời  [X] Tháo" % pname


func step_simulation(dt: float) -> void:
	if piece_id not in ["water_collector", "fish_trap"] or dt <= 0.0:
		return
	var interval := 85.0 if piece_id == "fish_trap" else GameConfig.COLLECTOR_BOTTLE_INTERVAL_SECONDS
	if water_stored >= GameConfig.COLLECTOR_MAX_BOTTLES:
		return
	water_progress += dt
	while water_progress >= interval and water_stored < GameConfig.COLLECTOR_MAX_BOTTLES:
		water_progress -= interval
		water_stored += 1


func take_water_bottle() -> bool:
	if piece_id != "water_collector" or water_stored <= 0:
		return false
	water_stored -= 1
	return true


func get_clearance_aabb() -> Vector3:
	match piece_id:
		"foundation", "floor", "roof":
			return Vector3(2.2, 0.4, 2.2)
		"wall", "doorway":
			return Vector3(2.1, 2.0, 0.24)
		"stairs":
			return Vector3(1.5, 0.7, 2.1)
		_:
			return Vector3(0.9, 0.9, 0.9)


func _build_visual_and_collision() -> void:
	var mat_planks := load("res://assets/materials/mat_wood_planks.tres")
	var mat_warm := load("res://assets/materials/mat_wood_warm.tres")
	var mat_dark := load("res://assets/materials/mat_wood_dark.tres")
	var mat_canvas := load("res://assets/materials/mat_canvas_cream.tres")
	var mat_stone := load("res://assets/materials/mat_coastal_stone.tres")
	var mat_barrel := load("res://assets/materials/mat_barrel_teal.tres")
	var mat_lantern := load("res://assets/materials/mat_lantern_warm.tres")

	var g := GameConfig.BUILD_GRID_SIZE_METERS
	var fy := GameConfig.FOUNDATION_DECK_Y_OFFSET_METERS

	match piece_id:
		"foundation":
			_add_part(Vector3(0.0, fy - 0.10, 0.0), Vector3(g, 0.20, g), mat_planks, true)
			for beam_z in [-0.95, 0.95]:
				_add_part(Vector3(0.0, fy - 0.25, beam_z), Vector3(g, 0.14, 0.13), mat_dark, false)
			for sx in [-1.04, 1.04]:
				for sz in [-1.04, 1.04]:
					_add_part(Vector3(sx, fy * 0.5 - 0.28, sz), Vector3(0.20, fy + 0.62, 0.20), mat_dark, false)
		"floor":
			_add_part(Vector3(0.0, -0.08, 0.0), Vector3(g, 0.16, g), mat_planks, true)
		"wall":
			_add_part(Vector3(0.0, 1.10, 0.0), Vector3(g, GameConfig.WALL_HEIGHT_METERS, 0.24), mat_planks, true)
			for px in [-1.08, 1.08]:
				_add_part(Vector3(px, 1.10, 0.0), Vector3(0.20, GameConfig.WALL_HEIGHT_METERS + 0.06, 0.28), mat_dark, false)
		"doorway":
			# Real open passable doorway: 1.16m clear center width x 1.92m clear height!
			_add_part(Vector3(-0.89, 1.10, 0.0), Vector3(0.62, GameConfig.WALL_HEIGHT_METERS, 0.24), mat_planks, true)
			_add_part(Vector3(0.89, 1.10, 0.0), Vector3(0.62, GameConfig.WALL_HEIGHT_METERS, 0.24), mat_planks, true)
			_add_part(Vector3(0.0, 2.06, 0.0), Vector3(1.16, 0.28, 0.26), mat_dark, true)
			for px in [-1.08, 1.08]:
				_add_part(Vector3(px, 1.10, 0.0), Vector3(0.18, GameConfig.WALL_HEIGHT_METERS + 0.04, 0.28), mat_dark, false)
		"roof":
			_add_part(Vector3(0.0, 0.08, 0.0), Vector3(g + 0.22, 0.14, g + 0.22), mat_canvas, true)
			for bz in [-1.05, 1.05]:
				_add_part(Vector3(0.0, 0.0, bz), Vector3(g + 0.16, 0.10, 0.12), mat_dark, false)
			for seam_x in [-0.84, 0.84]:
				_add_part(Vector3(seam_x, 0.157, 0.0), Vector3(0.033, 0.012, g + 0.17), mat_warm, false)
		"stairs":
			# 4 visual steps from (0, 0, +1.2) -> (0, +0.72, -1.2) + smooth snag-free sloped collider
			for i in 4:
				var t := float(i) / 3.0
				_add_part(Vector3(0.0, lerpf(0.09, fy - 0.08, t), lerpf(0.90, -0.90, t)), Vector3(1.62, 0.16, 0.62), mat_warm, false)
			for sx in [-0.76, 0.76]:
				_add_part(Vector3(sx, fy * 0.45, 0.0), Vector3(0.10, 0.14, g), mat_dark, false, atan2(fy, g))
			# Single smooth walkable ramp collision
			var col := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(1.64, 0.14, Vector2(g, fy).length() + 0.14)
			col.shape = bs
			col.position = Vector3(0.0, fy * 0.5 - 0.04, 0.0)
			col.rotation.x = atan2(fy, g)
			add_child(col)
		"chest":
			_add_part(Vector3(0.0, 0.26, 0.0), Vector3(1.06, 0.52, 0.68), mat_warm, true)
			var lid := MeshInstance3D.new()
			lid.mesh = load("res://assets/models/chest_lid.tres")
			lid.position = Vector3(0.0, 0.50, 0.0)
			lid.material_override = mat_warm
			add_child(lid)
			_add_part(Vector3(0.0, 0.46, 0.35), Vector3(0.20, 0.14, 0.06), mat_lantern, false)
			for brace_x in [-0.37, 0.37]:
				_add_part(Vector3(brace_x, 0.25, 0.345), Vector3(0.085, 0.44, 0.035), mat_dark, false)
		"large_chest":
			_add_part(Vector3(0, 0.40, 0), Vector3(1.50, 0.79, 0.84), mat_dark, true)
			_add_part(Vector3(0, 0.79, 0), Vector3(1.55, 0.17, 0.90), mat_warm, false)
			for band in [-0.47, 0.47]:
				_add_part(Vector3(band, 0.45, 0.44), Vector3(0.13, 0.76, 0.045), mat_barrel, false)
			_add_part(Vector3(0, 0.67, 0.45), Vector3(0.19, 0.15, 0.07), mat_lantern, false)
		"hammock":
			for side in [-0.89, 0.89]:
				_add_cyl(Vector3(side, 0.66, 0.0), 0.06, 1.32, mat_dark, true)
				_add_part(Vector3(side * 0.84, 0.93, 0.0), Vector3(0.40, 0.054, 0.48), mat_canvas, false, 0.0)
			_add_part(Vector3(0.0, 0.76, 0.0), Vector3(1.48, 0.14, 0.61), mat_canvas, true, 0.0, true)
		"beacon_lantern":
			_add_cyl(Vector3(0.0, 0.98, 0.0), 0.085, 1.96, mat_dark, true)
			_add_part(Vector3(0.0, 1.97, 0.0), Vector3(0.44, 0.11, 0.44), mat_dark, false)
			_add_part(Vector3(0.0, 2.20, 0.0), Vector3(0.43, 0.36, 0.43), mat_lantern, true, 0.0, true)
			_add_part(Vector3(0.0, 2.44, 0.0), Vector3(0.54, 0.13, 0.54), mat_warm, false)
			var beacon := OmniLight3D.new()
			beacon.name = "LanternLight"
			beacon.position.y = 2.25
			beacon.light_energy = 0.0
			beacon.light_color = Color("#FFC078")
			beacon.omni_range = 28.0
			add_child(beacon)
		"fish_trap":
			_add_part(Vector3(0.0, 0.18, 0.0), Vector3(0.70, 0.31, 0.9), mat_dark, true, 0.0, true)
			for k in 6:
				var a := float(k) * TAU / 6.0
				_add_part(Vector3(cos(a) * 0.39, 0.17, sin(a) * 0.43), Vector3(0.08, 0.34, 0.08), mat_warm, false)
			_add_part(Vector3(0.0, 0.32, 0.0), Vector3(0.72, 0.065, 0.92), mat_planks, false)
		"campfire":
			for k in 6:
				var a := float(k) * TAU / 6.0
				_add_part(Vector3(cos(a) * 0.42, 0.12, sin(a) * 0.42), Vector3(0.24, 0.22, 0.24), mat_stone, false)
			_add_part(Vector3(0.0, 0.14, 0.0), Vector3(0.75, 0.24, 0.75), mat_dark, true)
			_add_flame(Vector3(0.0, 0.46, 0.0), 0.23, 0.46, -0.16, Color("#F68A48"))
			_add_flame(Vector3(-0.13, 0.39, 0.05), 0.12, 0.36, 0.33, Color("#D95E39"))
			_add_flame(Vector3(0.08, 0.36, 0.13), 0.12, 0.29, -0.23, Color("#FFCB76"))
			var light := OmniLight3D.new()
			light.position = Vector3(0.0, 0.75, 0.0)
			light.light_color = Color("#FFB868")
			light.light_energy = 0.64
			light.omni_range = 3.8
			light.shadow_enabled = false
			add_child(light)
		"workbench", "research":
			_add_part(Vector3(0.0, 0.86, 0.0), Vector3(1.56, 0.14, 0.86), mat_warm, true)
			for lx in [-0.64, 0.64]:
				for lz in [-0.30, 0.30]:
					_add_part(Vector3(lx, 0.42, lz), Vector3(0.12, 0.84, 0.12), mat_dark, false)
			_add_part(Vector3(0.0, 0.44, 0.0), Vector3(1.42, 0.86, 0.76), mat_planks, true, 0.0, true)
			_add_part(Vector3(-0.35, 0.98, 0.0), Vector3(0.32, 0.08, 0.24), mat_barrel, false)
			_add_part(Vector3(0.22, 0.96, -0.04), Vector3(0.39, 0.055, 0.08), mat_stone, false)
			_add_part(Vector3(0.38, 1.03, -0.04), Vector3(0.11, 0.10, 0.13), mat_warm, false)
			if piece_id == "research":
				_add_part(Vector3(0.06, 0.96, 0.19), Vector3(0.50, 0.036, 0.32), mat_canvas, false)
				_add_part(Vector3(-0.5, 1.11, -0.2), Vector3(0.19, 0.37, 0.19), mat_lantern, false)
		"water_collector":
			_add_part(Vector3(0.0, 0.36, 0.0), Vector3(0.84, 0.72, 0.84), mat_dark, true)
			_add_cyl(Vector3(0.0, 1.12, 0.0), 0.38, 0.86, mat_barrel, true)
			_add_part(Vector3(0.0, 1.82, 0.0), Vector3(1.12, 0.08, 1.12), mat_canvas, false, 0.22)
		"air_pump":
			_add_part(Vector3(0.0, 0.18, 0.0), Vector3(0.95, 0.36, 0.78), mat_stone, false)
			_add_cyl(Vector3(-0.20, 0.75, 0.0), 0.16, 0.92, mat_barrel, false)
			_add_cyl(Vector3(0.22, 0.64, 0.0), 0.08, 0.88, mat_warm, false)
			_add_part(Vector3(0.22, 1.12, 0.0), Vector3(0.46, 0.08, 0.10), mat_dark, false)
			_add_part(Vector3(0.0, 0.58, 0.0), Vector3(0.96, 1.16, 0.78), mat_stone, true, 0.0, true)


func _add_flame(at: Vector3, radius: float, height: float, tilt: float, tint: Color) -> void:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.015
	cone.bottom_radius = radius
	cone.height = height
	cone.radial_segments = 6
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = tint
	var flame := MeshInstance3D.new()
	flame.mesh = cone
	flame.position = at
	flame.rotation.z = tilt
	flame.material_override = material
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(flame)


func _add_part(pos: Vector3, size: Vector3, mat: Material, with_col: bool, rot_x: float = 0.0, col_only: bool = false) -> void:
	if not col_only:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = size
		mi.mesh = bm
		mi.position = pos
		mi.rotation.x = rot_x
		mi.material_override = mat
		add_child(mi)
	if with_col and _preview_material == null:
		var col := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		col.shape = bs
		col.position = pos
		col.rotation.x = rot_x
		add_child(col)


func _add_cyl(pos: Vector3, radius: float, height: float, mat: Material, with_col: bool) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = 12
	mi.mesh = cm
	mi.position = pos
	mi.material_override = mat
	add_child(mi)
	if with_col and _preview_material == null:
		var col := CollisionShape3D.new()
		var cs := CylinderShape3D.new()
		cs.radius = radius
		cs.height = height
		col.shape = cs
		col.position = pos
		add_child(col)



func update_beacon(daylight: float) -> void:
	var beacon := get_node_or_null("LanternLight") as OmniLight3D
	if beacon:
		beacon.light_energy = 1.95 * (1.0 - smoothstep(0.12, 0.52, daylight))
