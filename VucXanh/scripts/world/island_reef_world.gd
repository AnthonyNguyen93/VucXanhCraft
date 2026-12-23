class_name IslandReefWorld
extends Node3D

## Builds the complete cohesive visual slice world from scratch:
## Coastal Beach Shelter -> Wooden Pier -> Turquoise Lagoon -> Coral-Framed Reef Arch -> Sunken Cargo Shipwreck Entrance.

signal wreck_entrance_reached

var _world_env: WorldEnvironment
var _env: Environment
var _horizon: Node3D
var _sun_light: DirectionalLight3D
var _water_mat: ShaderMaterial
var _sun_beams: Node3D
var _marine_snow: CPUParticles3D
var _dock_raft: Node3D
var _wreck_beacon: WreckBeacon
var wreck_hatch: LockedHatch
var signal_tower: PickupItem
var freshwater_spring: PickupItem

var _placed_root: Node3D
var _items_root: Node3D
var placed_pieces: Array[PlacedPiece] = []
var world_items: Array[PickupItem] = []

var _plant_sways: Array[Dictionary] = []
var fish: Array[ReefFish] = []
var _wildlife_time := 0.0
var _sting_cooldown := 0.0
var _vent_refill_cooldown := 0.0
var _vent_source := Vector3.ZERO
var _wreck: Node3D
var _jellies: Array[Dictionary] = []
var expedition: ExpeditionWorld
var legacy_route := true
var _bubbles: Array[Dictionary] = []


func _ready() -> void:
	_setup_sky_and_sun()
	_build_terrain()
	_build_outer_terrain()
	_build_horizon_islands_and_clouds()
	_build_island_shelter_and_framing()
	_build_pier_and_sailboat()
	_build_cover_landmarks()
	_build_water_surface_and_volume()
	_build_marine_snow()
	_build_underwater_reef_and_wreck()
	_placed_root = Node3D.new()
	_placed_root.name = "PlayerBuildings"
	add_child(_placed_root)
	_items_root = Node3D.new()
	_items_root.name = "WorldInteractables"
	add_child(_items_root)
	expedition = ExpeditionWorld.new()
	expedition.world = self
	add_child(expedition)
	spawn_default_world_items()


func get_spawn_transform() -> Transform3D:
	var sx := -15.4
	var sz := 3.2
	var sy := get_terrain_height(sx, sz) + 0.14
	return Transform3D(Basis(Vector3.UP, deg_to_rad(-72.0)), Vector3(sx, sy, sz))


func get_terrain_height(x: float, z: float) -> float:
	var height := _base_terrain_height(x, z)
	var wreck := GameConfig.HERO_WRECK_POS
	var offset := Vector2(x - wreck.x, z - wreck.z).rotated(deg_to_rad(56.0))
	var bank := (1.0 - smoothstep(4.0, 9.4, absf(offset.x))) * (1.0 - smoothstep(0.4, 3.0, absf(offset.y)))
	var crest := _base_terrain_height(wreck.x, wreck.z) + 1.31
	return lerpf(height, maxf(height, crest), bank)


func _base_terrain_height(x: float, z: float) -> float:
	# Keep a wide, gentle cream-sand beach apron around shelter, spawn, and pier (y ≈ 0.35..0.95)
	# with grassy island hill rising further west (x < -17) so spawn stands on warm sand!
	var hill_dist := Vector2((x + 24.5) * 0.82, z * 0.90).length()
	var island_h := clampf(1.0 - smoothstep(4.0, 14.5, hill_dist), 0.0, 1.0) * 2.25
	if x < -1.5:
		var beach_t := clampf((-1.5 - x) / 14.0, 0.0, 1.0)
		island_h = maxf(island_h, beach_t * 0.95)

	var sea_drop := 0.0
	if x > -1.5:
		var d_east := x + 1.5
		sea_drop = -clampf(d_east / 14.0, 0.0, 1.0) * 3.4
		if x > 14.0:
			var deep_t := clampf((x - 14.0) / 34.0, 0.0, 1.0)
			sea_drop -= smoothstep(0.0, 1.0, deep_t) * 6.2
			var bank := smoothstep(4.2, 13.5, absf(z - 1.5))
			sea_drop += bank * 2.2 * deep_t

	var undulation := sin(x * 0.16) * cos(z * 0.18) * 0.16 + cos((x + z) * 0.11) * 0.10
	var home_height := island_h + sea_drop + undulation * (0.30 if x > -16.0 and x < 14.0 else 0.8)
	var home_edge := maxf(maxf(-x - 32.0, x - 63.0), absf(z) - 33.0)
	if home_edge <= 0.0:
		return home_height
	var base := lerpf(home_height, ExpeditionWorld.seabed(x, z), smoothstep(0.0, 25.0, home_edge))
	if x < -32.0:
		var offset := Vector2(x, z) - GameConfig.WESTERN_FOREST
		var distance := Vector2(offset.x * 0.85, offset.y * 1.10).length()
		var crest := 10.8 + sin(x * 0.32) * cos(z * 0.23) * 1.04
		var forest := lerpf(crest, -12.0, smoothstep(5.0, 44.0, distance))
		base = lerpf(base, maxf(base, forest), smoothstep(32.0, 56.0, -x))
	return base


func update_atmosphere(submerged: bool, depth_m: float, eye: Vector3) -> void:
	if _env == null:
		return
	if _marine_snow:
		_marine_snow.position = eye
		_marine_snow.emitting = submerged
		_marine_snow.visible = submerged
	var hold_shadow := 0.0
	if submerged and _wreck != null:
		var local := _wreck.to_local(eye)
		if local.x > -2.25 and local.x < 1.05 and local.y > -0.12 and local.y < 2.45 and local.z < 0.15:
			hold_shadow = smoothstep(-2.70, -1.85, local.z)
	if _sun_beams != null:
		_sun_beams.visible = submerged and hold_shadow < 0.35
	_horizon.visible = not submerged
	_env.fog_sky_affect = 1.0 if submerged else 0.12
	var daylight := expedition.daylight() if expedition else 1.0
	var twilight := 1.0 - absf(daylight * 2.0 - 1.0)
	_sun_light.light_color = Color("#9EC9F7").lerp(Color("#FFF1D1"), daylight).lerp(Color("#FFAA72"), twilight)
	_env.background_energy_multiplier = lerpf(0.32, 1.0, daylight)
	if submerged:
		var t := smoothstep(2.4, 14.0, depth_m)
		hold_shadow = maxf(hold_shadow, smoothstep(26.0, 59.0, depth_m) * 0.88)
		_env.fog_enabled = true
		_env.fog_light_color = Color("#218D9F").lerp(Color("#083557"), t).lerp(Color("#071316"), hold_shadow)
		_env.fog_density = lerpf(0.033, 0.058, t)
		_env.ambient_light_color = Color("#9BD5CF").lerp(Color("#547F9C"), t)
		_env.ambient_light_energy = lerpf(lerpf(0.45, 0.16, t), 0.07, hold_shadow)
		if _sun_light != null:
			_sun_light.light_energy = lerpf(lerpf(0.60, 0.26, t) * lerpf(0.38, 1.0, daylight), 0.035, hold_shadow)
	else:
		_env.fog_enabled = true
		_env.fog_light_color = Color("#27405B").lerp(Color("#BDDCE5"), daylight).lerp(Color("#F6BE99"), twilight)
		_env.fog_density = 0.0018
		_env.ambient_light_color = Color("#B8D1D8")
		_env.ambient_light_energy = lerpf(0.11, 0.38, daylight)
		if _sun_light != null:
			_sun_light.light_energy = lerpf(0.06, 0.78, daylight)


func reset_route_triggers() -> void:
	if _wreck_beacon != null:
		_wreck_beacon.reset_trigger()
	_wildlife_time = 0.0
	_sting_cooldown = 0.0
	_vent_refill_cooldown = 0.0
	for swimmer in fish:
		swimmer.reset()


func _process(delta: float) -> void:
	var t := float(Time.get_ticks_msec()) * 0.001
	if _water_mat != null:
		_water_mat.set_shader_parameter("time_sec", t)
	if _dock_raft != null and (not expedition or not expedition.raft_unlocked):
		_dock_raft.position.y = 0.22 + sin(t * 1.4) * 0.045
		_dock_raft.rotation_degrees.z = sin(t * 1.1) * 2.4
	for k in _plant_sways:
		var n := k["node"] as Node3D
		var ph := float(k["phase"])
		n.rotation_degrees.z = sin(t * 1.35 + ph) * 8.0 * float(k.get("amplitude", 1.0))
		n.rotation_degrees.x = cos(t * 1.05 + ph) * 5.0 * float(k.get("amplitude", 1.0))
	for b in _bubbles:
		var bn := b["node"] as Node3D
		bn.position.y += float(b["speed"]) * delta
		bn.position.x = float(b["ox"]) + sin(t * 2.2 + float(b["phase"])) * 0.14
		if bn.position.y > float(b.get("top", -0.35)):
			bn.position.y = float(b["oy"])


func step_world_simulation(sim_dt: float, diver: FirstPersonDiver) -> void:
	if sim_dt <= 0.0:
		return
	for p in placed_pieces:
		if is_instance_valid(p):
			var rain_bonus := 2.0 if p.piece_id == "water_collector" and expedition != null and expedition.clock >= 545.0 and expedition.clock < 640.0 else 1.0
			p.step_simulation(sim_dt * rain_bonus)
			if p.piece_id == "beacon_lantern" and expedition != null:
				p.update_beacon(expedition.daylight())
	for wi in world_items:
		if is_instance_valid(wi):
			wi.step_simulation(sim_dt)
	_wildlife_time += sim_dt
	if expedition != null:
		expedition.step(sim_dt, diver)
	_sting_cooldown = maxf(0.0, _sting_cooldown - sim_dt)
	_vent_refill_cooldown = maxf(0.0, _vent_refill_cooldown - sim_dt)
	var eye := diver.head_pivot.global_position
	for swimmer in fish:
		var at := swimmer.position
		if swimmer.visible and at.distance_squared_to(eye) > 110.0 * 110.0:
			continue
		swimmer.step(sim_dt, _wildlife_time, eye, diver.is_submerged and absf(eye.y - at.y) < 1.6, get_terrain_height(at.x, at.z))
	for jelly in _jellies:
		var node: Node3D = jelly["node"]
		node.position.y = float(jelly["base_y"]) + sin(_wildlife_time * 1.4 + float(jelly["phase"])) * 0.26
		if diver.is_submerged and _sting_cooldown <= 0.0:
			var away := diver.global_position + Vector3.UP * 0.8 - node.global_position
			if away.length_squared() < 0.75 * 0.75:
				_sting_cooldown = 2.2
				diver.apply_jelly_sting(away)
	if diver.is_submerged and _vent_refill_cooldown <= 0.0:
		var offset := eye - _vent_source
		if Vector2(offset.x, offset.z).length() < 0.88 and offset.y >= 0.25 and offset.y < 2.5:
			if diver.survival.receive_vent_air(24.0):
				_vent_refill_cooldown = 32.0
				diver.status_toast.emit("Bọt khí đã nạp thêm khí · Cột bọt cần hồi lại.")
				diver.sound_cue.emit("surface")


func _setup_sky_and_sun() -> void:
	_world_env = WorldEnvironment.new()
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#1668C4")
	sky_mat.sky_horizon_color = Color("#C4F0FF")
	sky_mat.sky_curve = 0.11
	sky_mat.ground_bottom_color = Color("#134B5E")
	sky_mat.ground_horizon_color = Color("#6DC0C9")
	sky_mat.sun_angle_max = 4.0
	sky_mat.sun_curve = 0.08
	sky.sky_material = sky_mat
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color("#AEDEEB")
	_env.ambient_light_energy = 0.22
	_env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_world_env.environment = _env
	add_child(_world_env)

	_sun_light = DirectionalLight3D.new()
	_sun_light.rotation_degrees = Vector3(-38.0, -140.0, 0.0)
	_sun_light.light_color = Color("#FFEDDA")
	_sun_light.light_energy = 0.64
	_sun_light.shadow_enabled = true
	_sun_light.directional_shadow_max_distance = 58.0
	add_child(_sun_light)


func _build_terrain() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var min_x := -42.0
	var max_x := 86.0
	var min_z := -44.0
	var max_z := 44.0
	var step := 1.4
	var cols := int((max_x - min_x) / step)
	var rows := int((max_z - min_z) / step)
	for ix in cols + 1:
		var x := min_x + float(ix) * step
		for iz in rows + 1:
			var z := min_z + float(iz) * step
			var y := get_terrain_height(x, z)
			st.set_color(_terrain_color(x, y, z))
			st.add_vertex(Vector3(x, y, z))
	var stride := rows + 1
	for ix in cols:
		for iz in rows:
			var a := ix * stride + iz
			var b := (ix + 1) * stride + iz
			var c := ix * stride + (iz + 1)
			var d := (ix + 1) * stride + (iz + 1)
			st.add_index(a)
			st.add_index(b)
			st.add_index(d)
			st.add_index(a)
			st.add_index(d)
			st.add_index(c)
	st.generate_normals()
	var terrain := MeshInstance3D.new()
	terrain.name = "IslandAndSeabed"
	terrain.mesh = st.commit()
	terrain.material_override = load("res://assets/materials/mat_terrain.tres")
	add_child(terrain)
	terrain.create_trimesh_collision()


func _terrain_color(x: float, y: float, z: float) -> Color:
	if y >= 1.38:
		var grass_tone := 0.5 + 0.5 * sin(x * 0.25 + cos(z * 0.22) * 1.2)
		var grass := Color("#387B51").lerp(Color("#88B850"), grass_tone)
		var edge := clampf((y - 1.38) / 0.55, 0.0, 1.0)
		return Color("#DFCBA7").lerp(grass, edge)
	if y >= 0.05:
		var dry := smoothstep(0.05, 0.48, y)
		var dunes := 0.5 + 0.5 * sin(x * 0.52 + cos(z * 0.42) * 1.8)
		var dry_sand := Color("#E6C695").lerp(Color("#EADFC8"), dunes * 0.62)
		return Color("#C4AD8E").lerp(dry_sand, dry)
	if y >= -0.45:
		return Color("#C4AD8E").lerp(Color("#D6C29F"), smoothstep(0.0, 0.45, -y))
	if y >= -6.2:
		var t := clampf((-y - 0.45) / 5.75, 0.0, 1.0)
		return Color("#D2C19A").lerp(Color("#3A9E9A"), t)
	var deep_t := clampf((-y - 6.2) / 7.0, 0.0, 1.0)
	return Color("#3A9E9A").lerp(Color("#234762"), deep_t)


func _build_horizon_islands_and_clouds() -> void:
	var bg := Node3D.new()
	_horizon = bg
	bg.name = "DistantHorizon"
	add_child(bg)
	var mat_a := load("res://assets/materials/mat_island_far_a.tres")
	var mat_b := load("res://assets/materials/mat_island_far_b.tres")
	var mat_cloud := load("res://assets/materials/mat_cloud_soft.tres")
	var dome_a := load("res://assets/models/island_a.tres")
	var dome_b := load("res://assets/models/island_b.tres")
	var cloud_m := load("res://assets/models/cloud_soft.tres")

	for hi in [
		[Vector3(144.0, -2.0, -24.0), Vector3(15.0, 11.5, 30.0), dome_a, mat_b],
		[Vector3(134.0, -2.0, -8.0), Vector3(11.0, 8.2, 22.0), dome_b, mat_a],
		[Vector3(150.0, -2.0, 20.0), Vector3(13.0, 8.6, 24.0), dome_a, mat_b],
		[Vector3(138.0, -2.0, 35.0), Vector3(10.0, 5.8, 19.0), dome_b, mat_a],
	]:
		var m := MeshInstance3D.new()
		# The old backdrop at x=134 now intersects the playable freighter route.
		m.position = Vector3(GameConfig.WORLD_EDGE + 52.0, 0.0, 0.0) + Vector3(hi[0] - Vector3(134, 0, 0)) * 2.4
		m.scale = hi[1] * 2.4
		m.mesh = hi[2]
		m.material_override = hi[3]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bg.add_child(m)

	for ci in [
		[Vector3(120.0, 16.0, 22.0), Vector3(7.5, 4.4, 12.5)],
		[Vector3(124.0, 13.5, -42.0), Vector3(6.8, 3.8, 10.5)],
		[Vector3(134.0, 18.5, -7.0), Vector3(6.6, 3.6, 10.2)],
		[Vector3(94.0, 14.0, 43.0), Vector3(7.0, 2.8, 10.2)],
		[Vector3(98.0, 21.0, 8.0), Vector3(6.7, 2.6, 13.4)],
		[Vector3(-74.0, 12.0, -41.0), Vector3(12.0, 2.7, 6.0)],
		[Vector3(-62.0, 17.0, -37.0), Vector3(8.0, 2.0, 5.0)],
		[Vector3(-42.0, 11.0, -76.0), Vector3(16.0, 2.9, 5.5)],
		[Vector3(-22.0, 15.0, -58.0), Vector3(10.0, 2.3, 4.2)],
	]:
		var c := MeshInstance3D.new()
		c.position = ci[0]
		c.scale = ci[1] * Vector3(1.0, 1.7, 1.0)
		c.mesh = cloud_m
		c.material_override = mat_cloud
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bg.add_child(c)


func _build_island_shelter_and_framing() -> void:
	var props := Node3D.new()
	props.name = "IslandShelterProps"
	add_child(props)

	var mat_planks := load("res://assets/materials/mat_wood_planks.tres")
	var mat_warm := load("res://assets/materials/mat_wood_warm.tres")
	var mat_dark := load("res://assets/materials/mat_wood_dark.tres")
	var mat_canvas := load("res://assets/materials/mat_canvas_cream.tres")
	var mat_barrel := load("res://assets/materials/mat_barrel_teal.tres")
	var mat_lantern := load("res://assets/materials/mat_lantern_warm.tres")
	var mat_stone := load("res://assets/materials/mat_coastal_stone.tres")
	var mat_leaf_a := load("res://assets/materials/mat_foliage_green.tres")
	var mat_leaf_b := load("res://assets/materials/mat_foliage_bright.tres")
	var mat_hibiscus := load("res://assets/materials/mat_hibiscus_coral.tres")
	var boulder_a := load("res://assets/models/boulder_a.tres")
	var boulder_b := load("res://assets/models/boulder_b.tres")
	var leaf_mesh := load("res://assets/models/leaf_cluster.tres")
	var hib_mesh := load("res://assets/models/hibiscus.tres")

	# Intentional palm trees: overhanging left foreground palm framing upper-left corner + perimeter palms
	for ps in [
		{"pos": Vector2(-15.0, -0.8), "scale": 0.90, "rot": Vector3(6.0, 32.0, -18.0)},
		{"pos": Vector2(-21.2, -7.2), "scale": 1.12, "rot": Vector3(-4.0, 18.0, 7.0)},
		{"pos": Vector2(-12.2, -10.4), "scale": 0.96, "rot": Vector3(-3.0, 148.0, 9.0)},
		{"pos": Vector2(-5.1, 6.9), "scale": 1.08, "rot": Vector3(-12, 14, -9)},
		{"pos": Vector2(-4.2, -8.9), "scale": 1.18, "rot": Vector3(7, 0, -12)},
		{"pos": Vector2(-19.5, 9.2), "scale": 1.02, "rot": Vector3(5.0, 62.0, -8.0)},
	]:
		var pc: Vector2 = ps["pos"]
		var py := get_terrain_height(pc.x, pc.y)
		var palm := _make_palm_node()
		palm.position = Vector3(pc.x, py - 0.14, pc.y)
		palm.rotation_degrees = ps["rot"]
		var sc := float(ps["scale"])
		palm.scale = Vector3(sc, sc, sc)
		props.add_child(palm)
		_add_contact_shadow(props, Vector3(pc.x, py + 0.02, pc.y), 0.72 * sc, 0.72 * sc)

	# Grouped low tropical leaf clusters & coral hibiscus blooms framing far-left corner & shelter flanks (never blocking shelter!)
	for bi in [
		[Vector2(-14.3, 0.3), 0.88, true],
		[Vector2(-15.6, -1.6), 0.96, false],
		[Vector2(-11.4, -6.4), 1.05, true],
		[Vector2(-5.4, -5.8), 0.92, false],
		[Vector2(-15.2, 7.2), 1.05, true],
		[Vector2(-11.6, 7.8), 0.62, false],
		[Vector2(-19.8, 1.8), 0.72, true],
		[Vector2(-17.7, -4.8), 0.75, false],
		[Vector2(-7.6, -7.2), 0.60, true],
		[Vector2(-5.1, 6.8), 1.15, true],
		[Vector2(-4.1, 6.4), 0.64, false],
		[Vector2(-5.8, 6.1), 0.72, true],
		[Vector2(-6.7, 3.8), 0.48, false],
	]:
		var bp: Vector2 = bi[0]
		var by := get_terrain_height(bp.x, bp.y)
		var grp := Node3D.new()
		grp.position = Vector3(bp.x, by - 0.04, bp.y)
		var bs := float(bi[1])
		grp.scale = Vector3(bs, bs * 0.78, bs)
		grp.rotation_degrees = Vector3(0.0, bp.x * 29.0, 0.0)
		var lm := MeshInstance3D.new()
		lm.mesh = leaf_mesh
		lm.material_override = mat_leaf_b if bool(bi[2]) else mat_leaf_a
		grp.add_child(lm)
		if bool(bi[2]):
			var fl := MeshInstance3D.new()
			fl.mesh = hib_mesh
			fl.position = Vector3(0.45, 0.42, 0.36)
			fl.rotation_degrees = Vector3(24.0, 35.0, -14.0)
			fl.material_override = mat_hibiscus
			grp.add_child(fl)
		props.add_child(grp)
		_add_contact_shadow(props, Vector3(bp.x, by + 0.02, bp.y), 0.78 * bs, 0.78 * bs)

	# Low smooth shoreline boulders tucked cleanly beside steps & water edge (unobstructed shelter view!)
	for rc in [
		[Vector2(-14.0, -0.5), Vector3(0.86, 0.50, 0.78), true],
		[Vector2(-4.2, 2.5), Vector3(0.82, 0.44, 0.76), false],
		[Vector2(-5.2, -7.8), Vector3(1.35, 0.78, 1.20), true],
		[Vector2(-18.8, 5.2), Vector3(1.15, 0.65, 1.05), false],
	]:
		var rp: Vector2 = rc[0]
		var rs: Vector3 = rc[1]
		var ry := get_terrain_height(rp.x, rp.y)
		_add_solid_mesh(props, Vector3(rp.x, ry + 0.06, rp.y), rs, mat_stone, boulder_a if bool(rc[2]) else boulder_b)
		_add_contact_shadow(props, Vector3(rp.x, ry + 0.02, rp.y), rs.x * 0.72, rs.z * 0.72)

	# Focal Small Beach Shelter (raised wooden deck, steps, chest, counter + jars, barrel, lantern, draped canvas roof)
	var sh_x := -8.8
	var sh_z := -3.4
	var sh_y := 1.02
	var shelter := Node3D.new()
	shelter.name = "BeachShelter"
	props.add_child(shelter)

	_add_solid_box(shelter, "ShelterDeck", Vector3(sh_x, sh_y - 0.12, sh_z), Vector3(6.2, 0.24, 4.2), mat_planks)
	for px in [sh_x - 2.8, sh_x + 2.8]:
		for pz in [sh_z - 1.8, sh_z + 1.8]:
			_add_solid_cyl(shelter, Vector3(px, sh_y - 0.72, pz), 0.13, 1.4, mat_dark)
			_add_contact_shadow(shelter, Vector3(px, maxf(get_terrain_height(px, pz) + 0.02, 0.2), pz), 0.34, 0.34)
	_add_contact_shadow(shelter, Vector3(sh_x, get_terrain_height(sh_x, sh_z) + 0.02, sh_z), 3.3, 2.2)

	# Open back plank wall (-Z) so west & front beach approach look directly into the shelter!
	_add_solid_box(shelter, "ShelterBackWall", Vector3(sh_x - 0.2, sh_y + 1.05, sh_z - 1.95), Vector3(5.1, 2.0, 0.24), mat_planks)
	_add_solid_box(shelter, "ShelterWallBeam", Vector3(sh_x - 0.2, sh_y + 2.10, sh_z - 1.88), Vector3(5.4, 0.16, 0.24), mat_dark)
	_add_solid_box(shelter, "CounterTop", Vector3(sh_x - 1.5, sh_y + 0.62, sh_z - 1.42), Vector3(2.2, 0.12, 0.68), mat_warm)
	for cx in [sh_x - 2.4, sh_x - 0.6]:
		_add_solid_box(shelter, "CounterLeg", Vector3(cx, sh_y + 0.30, sh_z - 1.42), Vector3(0.12, 0.60, 0.58), mat_dark)
	for jx in [-1.95, -1.45]:
		var jar := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.08
		cm.bottom_radius = 0.12
		cm.height = 0.26
		jar.mesh = cm
		jar.position = Vector3(sh_x + jx, sh_y + 0.80, sh_z - 1.42)
		jar.material_override = mat_canvas
		shelter.add_child(jar)

	# Wooden Chest with curved lid beside stairs matching the illustration
	var ch_pos := Vector3(sh_x - 2.05, sh_y + 0.26, sh_z + 1.05)
	_add_solid_box(shelter, "DeckChestBase", ch_pos, Vector3(1.06, 0.50, 0.68), mat_warm)
	var lid := MeshInstance3D.new()
	lid.mesh = load("res://assets/models/chest_lid.tres")
	lid.position = ch_pos + Vector3(0.0, 0.24, 0.0)
	lid.material_override = mat_warm
	shelter.add_child(lid)
	_add_contact_shadow(shelter, Vector3(ch_pos.x, sh_y + 0.015, ch_pos.z), 0.72, 0.48)

	# Blue water barrel on timber stand under right eave
	var bx := sh_x + 2.25
	var bz := sh_z - 0.75
	_add_solid_box(shelter, "BarrelStand", Vector3(bx, sh_y + 0.35, bz), Vector3(0.84, 0.70, 0.84), mat_dark)
	_add_solid_cyl(shelter, Vector3(bx, sh_y + 1.12, bz), 0.38, 0.88, mat_barrel)
	_add_contact_shadow(shelter, Vector3(bx, sh_y + 0.015, bz), 0.60, 0.60)

	# Awning posts & billowing cream canvas roof
	for ax in [sh_x - 2.8, sh_x + 2.8]:
		for side in [-1.0, 1.0]:
			var post_h := 2.37 if side < 0.0 else 2.07
			_add_solid_cyl(shelter, Vector3(ax, sh_y + post_h * 0.5, sh_z + side * 1.92), 0.09, post_h, mat_dark)
	_add_solid_box(shelter, "AwningBackRafter", Vector3(sh_x, sh_y + 2.24, sh_z - 1.92), Vector3(5.72, 0.20, 0.17), mat_dark)
	_add_solid_box(shelter, "AwningFrontRafter", Vector3(sh_x, sh_y + 2.05, sh_z + 1.92), Vector3(5.72, 0.13, 0.17), mat_dark)
	var awning := MeshInstance3D.new()
	awning.mesh = load("res://assets/models/draped_awning.tres")
	awning.position = Vector3(sh_x, sh_y + 2.09, sh_z)
	awning.material_override = mat_canvas
	shelter.add_child(awning)

	# Warm amber hanging lantern inside shelter
	var lan := MeshInstance3D.new()
	var lcm := CylinderMesh.new()
	lcm.top_radius = 0.11
	lcm.bottom_radius = 0.13
	lcm.height = 0.28
	lan.mesh = lcm
	lan.position = Vector3(sh_x - 0.75, sh_y + 1.62, sh_z - 0.85)
	lan.material_override = mat_lantern
	shelter.add_child(lan)
	var sh_light := OmniLight3D.new()
	sh_light.position = Vector3(sh_x - 0.75, sh_y + 1.40, sh_z - 0.45)
	sh_light.light_color = Color("#FFCD84")
	sh_light.light_energy = 0.95
	sh_light.omni_range = 6.5
	sh_light.shadow_enabled = false
	shelter.add_child(sh_light)


func _build_pier_and_sailboat() -> void:
	var pier := Node3D.new()
	pier.name = "WoodenPier"
	add_child(pier)

	var mat_planks := load("res://assets/materials/mat_wood_planks.tres")
	var mat_warm := load("res://assets/materials/mat_wood_warm.tres")
	var mat_dark := load("res://assets/materials/mat_wood_dark.tres")
	var mat_lantern := load("res://assets/materials/mat_lantern_warm.tres")
	var mat_sail := load("res://assets/materials/mat_sail_emblem.tres") as ShaderMaterial

	var py := 1.02
	# Veranda link + 3-step timber beach stairs backed by a smooth sloped collider for snag-free walking
	_add_solid_box(pier, "ShelterVeranda", Vector3(-3.6, py - 0.12, -2.55), Vector3(6.4, 0.24, 2.2), mat_planks)
	var st_sand_y := get_terrain_height(-8.2, 0.25)
	for i in 3:
		var t := float(i) / 2.0
		var st_vis := MeshInstance3D.new()
		var st_bm := BoxMesh.new()
		st_bm.size = Vector3(2.1, 0.16, 0.56)
		st_vis.mesh = st_bm
		st_vis.position = Vector3(-8.2, lerpf(py - 0.12, maxf(st_sand_y + 0.06, 0.28), t), lerpf(-1.1, -0.05, t))
		st_vis.material_override = mat_warm
		pier.add_child(st_vis)
	# Match the walking surface (rather than the collider center) to terrain and deck.
	_add_sloped_ramp_z(pier, Vector3(-8.2, get_terrain_height(-8.2, 0.72) - 0.09, 0.72),
		Vector3(-8.2, py - 0.09, -1.40), 2.18, 0.18)
	_add_contact_shadow(pier, Vector3(-8.2, st_sand_y + 0.02, -0.1), 1.2, 0.6)

	# Main pier extending east into turquoise water + smooth shore entry ramp + sea steps
	_add_solid_box(pier, "PierDeck", Vector3(5.1, py - 0.12, 0.0), Vector3(14.2, 0.24, 3.0), mat_planks)
	_add_sloped_ramp(pier, Vector3(-4.6, get_terrain_height(-4.6, 0.0) - 0.04, 0.0), Vector3(-1.95, py - 0.09, 0.0), 2.8, 0.18, mat_planks)
	_add_sloped_ramp(pier, Vector3(12.15, py - 0.09, 0.0), Vector3(15.6, -0.92, 0.0), 2.8, 0.18, mat_planks)
	for i in 3:
		var t := float(i) / 2.0
		var w_vis := MeshInstance3D.new()
		var w_bm := BoxMesh.new()
		w_bm.size = Vector3(0.60, 0.14, 2.6)
		w_vis.mesh = w_bm
		w_vis.position = Vector3(12.4 + float(i) * 0.88, lerpf(py - 0.10, -0.34, t), 0.0)
		w_vis.material_override = mat_warm
		pier.add_child(w_vis)

	for px in [-1.8, 2.0, 5.8, 9.6, 12.0]:
		for pz in [-1.36, 1.36]:
			_add_solid_cyl(pier, Vector3(px, -1.2, pz), 0.14, 4.2, mat_dark)
	_add_solid_box(pier, "PierCrate", Vector3(4.0, py + 0.30, -0.82), Vector3(0.68, 0.60, 0.68), mat_warm)

	# Pier end lantern beacon
	_add_solid_cyl(pier, Vector3(11.6, 1.65, -1.32), 0.09, 2.3, mat_dark)
	var bulb := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.18
	sm.height = 0.36
	bulb.mesh = sm
	bulb.position = Vector3(11.6, 2.82, -1.32)
	bulb.material_override = mat_lantern
	pier.add_child(bulb)

	# Stylized Sailboat Raft bobbing peacefully beside pier
	_dock_raft = Node3D.new()
	_dock_raft.name = "MooredSailRaft"
	_dock_raft.position = Vector3(8.4, 0.22, 5.5)
	_dock_raft.rotation_degrees = Vector3(0.0, -56.0, 0.0)
	_dock_raft.scale = Vector3(1.32, 1.32, 1.32)
	pier.add_child(_dock_raft)
	var hull := MeshInstance3D.new()
	hull.mesh = load("res://assets/models/raft_hull.tres")
	hull.material_override = mat_warm
	_dock_raft.add_child(hull)
	hull.create_convex_collision()
	_add_solid_box(_dock_raft, "RaftDeck", Vector3(0.0, 0.24, 0.0), Vector3(1.72, 0.18, 3.24), mat_planks)
	_add_solid_cyl(_dock_raft, Vector3(0.0, 1.65, 0.0), 0.06, 2.75, mat_dark)
	var sail := MeshInstance3D.new()
	sail.mesh = GouacheMeshes.lateen_sail()
	sail.material_override = mat_sail.duplicate()
	(sail.material_override as ShaderMaterial).set_shader_parameter("lit_color", Color("#FFA15E"))
	_dock_raft.add_child(sail)


func _build_cover_landmarks() -> void:
	# Dot 9: make the opening view read like the cover art - rocky hill
	# under the lighthouse, thatched hut roof, extra framing palms and
	# puffy white clouds over the bay. Visual only; no gameplay change.
	var props := Node3D.new()
	props.name = "CoverLandmarks"
	add_child(props)
	var mat_stone := load("res://assets/materials/mat_coastal_stone.tres")
	var boulder_a := load("res://assets/models/boulder_a.tres")
	var boulder_b := load("res://assets/models/boulder_b.tres")
	var tower_pos := GameConfig.SIGNAL_TOWER_POS
	var rock_index := 0
	for rock in [
		[Vector3(tower_pos.x - 2.6, 0.0, tower_pos.z - 2.2), Vector3(3.4, 2.6, 3.0), true],
		[Vector3(tower_pos.x + 2.4, 0.0, tower_pos.z + 2.6), Vector3(3.0, 2.2, 2.8), false],
		[Vector3(tower_pos.x - 1.2, 0.0, tower_pos.z + 3.4), Vector3(2.6, 1.9, 2.4), true],
		[Vector3(tower_pos.x + 3.2, 0.0, tower_pos.z - 1.8), Vector3(2.4, 1.7, 2.2), false],
		[Vector3(tower_pos.x - 4.4, 0.0, tower_pos.z + 0.6), Vector3(2.2, 1.5, 2.0), false],
	]:
		var rp: Vector3 = rock[0]
		var hill_rock := MeshInstance3D.new()
		hill_rock.name = "LighthouseRockHill%d" % rock_index
		rock_index += 1
		hill_rock.mesh = boulder_a if bool(rock[2]) else boulder_b
		hill_rock.position = Vector3(rp.x, get_terrain_height(rp.x, rp.z) + 0.25, rp.z)
		hill_rock.scale = rock[1]
		hill_rock.material_override = mat_stone
		props.add_child(hill_rock)

	# Thatched gable roof over the beach shelter, like the cover hut.
	var mat_thatch := StandardMaterial3D.new()
	mat_thatch.albedo_color = Color("#9A6B3F")
	mat_thatch.roughness = 0.95
	for roof_index in 2:
		var side := -1.0 if roof_index == 0 else 1.0
		var roof_panel := MeshInstance3D.new()
		roof_panel.name = "ShelterThatchedRoof%d" % roof_index
		var roof_mesh := BoxMesh.new()
		roof_mesh.size = Vector3(6.6, 0.16, 2.85)
		roof_panel.mesh = roof_mesh
		roof_panel.position = Vector3(-8.8, 3.95, -3.4 + side * 1.12)
		roof_panel.rotation_degrees = Vector3(side * 31.0, 0.0, 0.0)
		roof_panel.material_override = mat_thatch
		props.add_child(roof_panel)
	var ridge := MeshInstance3D.new()
	ridge.name = "ShelterRoofRidge"
	var ridge_mesh := CylinderMesh.new()
	ridge_mesh.top_radius = 0.14
	ridge_mesh.bottom_radius = 0.14
	ridge_mesh.height = 6.7
	ridge.mesh = ridge_mesh
	ridge.position = Vector3(-8.8, 4.68, -3.4)
	ridge.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	ridge.material_override = mat_thatch
	props.add_child(ridge)

	# Extra framing palms around spawn/shelter/pier, cover composition.
	var cover_palm_index := 0
	for palm_spec in [
		[Vector2(-13.6, 6.8), 1.22, 40.0],
		[Vector2(-6.2, -7.6), 1.30, 165.0],
		[Vector2(-2.6, 5.4), 1.05, 285.0],
		[Vector2(-18.6, -4.6), 1.18, 95.0],
	]:
		var pp: Vector2 = palm_spec[0]
		var cover_palm := _make_palm_node()
		cover_palm.name = "CoverPalm%d" % cover_palm_index
		cover_palm_index += 1
		cover_palm.position = Vector3(pp.x, get_terrain_height(pp.x, pp.y) - 0.14, pp.y)
		cover_palm.rotation_degrees = Vector3(0.0, float(palm_spec[2]), 0.0)
		var palm_scale := float(palm_spec[1])
		cover_palm.scale = Vector3.ONE * palm_scale
		props.add_child(cover_palm)
		_add_contact_shadow(props, Vector3(pp.x, get_terrain_height(pp.x, pp.y) + 0.02, pp.y), 0.85, 0.85)

	# Puffy white cover clouds over the bay and behind the lighthouse.
	var mat_cloud := StandardMaterial3D.new()
	mat_cloud.albedo_color = Color("#FFFFFF")
	mat_cloud.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var cover_cloud_index := 0
	for cloud_spec in [
		[Vector3(38.0, 24.0, -30.0), 7.0],
		[Vector3(55.0, 29.0, 14.0), 9.0],
		[Vector3(-48.0, 26.0, -24.0), 8.0],
		[Vector3(12.0, 27.0, 42.0), 6.5],
	]:
		var cloud := Node3D.new()
		cloud.name = "CoverCloud%d" % cover_cloud_index
		cover_cloud_index += 1
		cloud.position = cloud_spec[0]
		props.add_child(cloud)
		var cloud_scale := float(cloud_spec[1])
		for puff in 5:
			var puff_node := MeshInstance3D.new()
			var puff_mesh := SphereMesh.new()
			puff_mesh.radius = 1.0
			puff_mesh.height = 2.0
			puff_mesh.radial_segments = 12
			puff_mesh.rings = 7
			puff_node.mesh = puff_mesh
			puff_node.position = Vector3((float(puff) - 2.0) * cloud_scale * 0.42,
				sin(float(puff) * 1.7) * cloud_scale * 0.10, cos(float(puff) * 2.1) * cloud_scale * 0.14)
			puff_node.scale = Vector3(cloud_scale * (0.55 - absf(float(puff) - 2.0) * 0.09),
				cloud_scale * 0.30, cloud_scale * 0.42)
			puff_node.material_override = mat_cloud
			puff_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cloud.add_child(puff_node)


func _build_water_surface_and_volume() -> void:
	var surf := MeshInstance3D.new()
	surf.name = "WaterSurface"
	surf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var min_x := -GameConfig.WORLD_EDGE
	var max_x := GameConfig.WORLD_EDGE
	var min_z := -GameConfig.WORLD_EDGE
	var max_z := GameConfig.WORLD_EDGE
	var step := 5.0
	var cols := int((max_x - min_x) / step)
	var rows := int((max_z - min_z) / step)
	for ix in cols + 1:
		var x := min_x + float(ix) * step
		for iz in rows + 1:
			var z := min_z + float(iz) * step
			var depth := clampf((0.0 - get_terrain_height(x, z)) / 9.5, 0.0, 1.0)
			st.set_color(Color(depth, 0.0, 0.0, 1.0))
			st.add_vertex(Vector3(x, 0.0, z))
	var stride := rows + 1
	for ix in cols:
		for iz in rows:
			var a := ix * stride + iz
			var b := (ix + 1) * stride + iz
			var c := ix * stride + (iz + 1)
			var d := (ix + 1) * stride + (iz + 1)
			st.add_index(a)
			st.add_index(b)
			st.add_index(d)
			st.add_index(a)
			st.add_index(d)
			st.add_index(c)
	st.generate_normals()
	surf.mesh = st.commit()
	_water_mat = load("res://assets/materials/mat_water.tres")
	surf.material_override = _water_mat
	add_child(surf)

	var water_area := Area3D.new()
	water_area.name = "WaterVolume"
	water_area.collision_layer = 4
	water_area.collision_mask = 2
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(GameConfig.WORLD_EDGE * 2.0, 72.0, GameConfig.WORLD_EDGE * 2.0)
	col.shape = bs
	col.position = Vector3(0.0, -36.0, 0.0)
	water_area.add_child(col)
	add_child(water_area)


func _build_underwater_reef_and_wreck() -> void:
	var uw := Node3D.new()
	uw.name = "UnderwaterReefAndWreck"
	add_child(uw)

	var rock_near := load("res://assets/materials/mat_uw_rock_near.tres")
	var rock_mid := load("res://assets/materials/mat_uw_rock_mid.tres")
	var rock_far := load("res://assets/materials/mat_uw_rock_far.tres")
	var coral_a := load("res://assets/materials/mat_coral_orange.tres")
	var coral_b := load("res://assets/materials/mat_coral_warm.tres")
	var kelp_mat := load("res://assets/materials/mat_kelp_green.tres")
	var jelly_mat := load("res://assets/materials/mat_jelly_glow.tres")
	var beam_mat := load("res://assets/materials/mat_sun_beam.tres")

	var boulder_a := load("res://assets/models/boulder_a.tres")
	var boulder_b := load("res://assets/models/boulder_b.tres")
	var coral_fan := GouacheMeshes.build_coral_fan()
	var coral_cluster := GouacheMeshes.branching_coral()
	var plates := GouacheMeshes.table_coral()
	var gold := coral_a.duplicate() as ShaderMaterial
	gold.set_shader_parameter("lit_color", Color("#FFB948"))
	gold.set_shader_parameter("shadow_color", Color("#BA4934"))
	var kelp_m := load("res://assets/models/kelp_ribbon.tres")

	# Diagonal sunbeams streaming through turquoise water
	_sun_beams = Node3D.new()
	_sun_beams.visible = false
	uw.add_child(_sun_beams)
	var pm := PlaneMesh.new()
	pm.size = Vector2(5.2, 26.0)
	var beam_index := 0
	for bp in [Vector3(19.0, -4.0, -4.0), Vector3(23.0, -4.5, -2.5), Vector3(27.0, -5.0, 3.0), Vector3(31.5, -5.5, 1.5), Vector3(36.0, -6.0, -3.5), Vector3(41.5, -6.5, 4.5)]:
		for ry in [-23.0]:
			var bm := MeshInstance3D.new()
			bm.name = "SunBeam%d" % beam_index
			beam_index += 1
			bm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			bm.mesh = pm
			bm.position = bp
			bm.rotation_degrees = Vector3(82.0, float(ry), -24.0)
			bm.material_override = beam_mat
			_sun_beams.add_child(bm)

	# Natural Rocky Reef Arch with trimesh collision keeping center tunnel open while piers & crown stay solid
	var arch_y := get_terrain_height(31.0, 1.5)
	var arch := MeshInstance3D.new()
	arch.mesh = load("res://assets/models/rock_arch.tres")
	arch.position = Vector3(31.0, arch_y - 0.5, 1.5)
	arch.material_override = rock_near
	uw.add_child(arch)
	arch.create_trimesh_collision()
	_add_solid_mesh(uw, Vector3(30.8, arch_y + 1.0, -4.2), Vector3(2.8, 3.2, 2.4), rock_near, boulder_a)
	_add_solid_mesh(uw, Vector3(31.2, arch_y + 1.1, 7.2), Vector3(2.9, 3.3, 2.5), rock_near, boulder_b)
	_add_solid_mesh(uw, Vector3(30.5, arch_y + 4.3, -2.4), Vector3(2.3, 1.8, 2.1), rock_near, boulder_b)
	_add_solid_mesh(uw, Vector3(31.4, arch_y + 4.5, 5.4), Vector3(2.4, 1.9, 2.2), rock_near, boulder_a)
	# Decorative facets let the arch read as several layers of stone from the swim lane.
	_add_solid_mesh(uw, Vector3(29.3, arch_y + 0.35, -3.9), Vector3(1.15, 0.82, 1.25), rock_mid, boulder_b, false)
	_add_solid_mesh(uw, Vector3(29.7, arch_y + 0.28, 6.3), Vector3(1.32, 0.84, 1.18), rock_mid, boulder_a, false)
	_add_solid_mesh(uw, Vector3(30.0, arch_y + 4.4, -1.9), Vector3(1.04, 0.62, 0.85), rock_mid, boulder_a, false)

	# Depth-layered rock shelves behind the sunken wreck (clamped cleanly underwater y <= -4.8!)
	for cr in [
		[Vector2(18.5, -8.8), Vector3(3.4, 2.0, 2.8), 0],
		[Vector2(19.5, 10.2), Vector3(3.6, 2.1, 3.0), 0],
		[Vector2(26.5, -10.5), Vector3(4.2, 2.6, 3.4), 0],
		[Vector2(28.0, 12.8), Vector3(4.4, 2.8, 3.6), 0],
		[Vector2(39.0, -10.5), Vector3(4.6, 3.0, 3.8), 0],
		[Vector2(57.5, 14.0), Vector3(6.4, 3.4, 5.4), 1],
		[Vector2(61.5, 3.5), Vector3(8.2, 4.2, 7.2), 1],
		[Vector2(59.5, -7.0), Vector3(6.8, 3.6, 5.8), 1],
		[Vector2(76.0, 9.0), Vector3(10.0, 4.4, 9.2), 2],
		[Vector2(78.0, -4.0), Vector3(11.0, 4.6, 10.2), 2],
	]:
		var cp: Vector2 = cr[0]
		var cs: Vector3 = cr[1]
		var layer := int(cr[2])
		var cy := get_terrain_height(cp.x, cp.y)
		var mat_r: Material = rock_near if layer == 0 else (rock_mid if layer == 1 else rock_far)
		var rock_y := minf(cy - cs.y * 0.04, -4.8)
		_add_solid_mesh(uw, Vector3(cp.x, rock_y, cp.y), cs, mat_r, boulder_a if layer != 1 else boulder_b)

	# Intentional groups of coral & swaying kelp flanking both sides of the open central swim lane
	var coral_groups := [
		[Vector2(21.0, -4.6), 1.85, true, false, 18.0],
		[Vector2(22.2, -5.6), 1.55, false, true, -42.0],
		[Vector2(21.6, 5.8), 1.90, true, false, 65.0],
		[Vector2(23.2, 4.4), 1.50, false, true, -18.0],
		[Vector2(23.8, -3.4), 1.55, true, false, 44.0],
		[Vector2(28.0, -2.8), 1.75, true, false, -30.0],
		[Vector2(28.2, 4.4), 1.80, false, false, 52.0],
		[Vector2(29.2, -4.2), 1.95, true, false, -20.0],
		[Vector2(30.6, -3.3), 1.45, false, true, 125.0],
		[Vector2(30.0, 6.4), 1.90, true, false, 48.0],
		[Vector2(31.4, 7.6), 1.50, false, true, -78.0],
		[Vector2(39.0, -5.6), 1.80, true, true, 12.0],
		[Vector2(39.6, 7.6), 1.85, false, false, 95.0],
	]
	for cg in coral_groups:
		var cp: Vector2 = cg[0]
		var cy := get_terrain_height(cp.x, cp.y)
		var m := MeshInstance3D.new()
		m.mesh = coral_cluster if bool(cg[2]) else coral_fan
		m.position = Vector3(cp.x, cy - 0.04, cp.y)
		var s := float(cg[1])
		m.scale = Vector3(s, s, s)
		m.rotation_degrees = Vector3(0.0, float(cg[4]), 0.0)
		m.material_override = coral_b if bool(cg[3]) else coral_a
		uw.add_child(m)
		var shelf := MeshInstance3D.new()
		shelf.mesh = plates
		var bank := cp + Vector2(0.48, signf(cp.y) * 0.52) * s
		shelf.position = Vector3(bank.x, get_terrain_height(bank.x, bank.y) - 0.06, bank.y)
		shelf.scale = Vector3.ONE * s * 0.63
		shelf.rotation.y = cp.x
		shelf.material_override = gold if bool(cg[2]) else coral_b
		uw.add_child(shelf)

	# Dot 9: cover-art coral colours (hot pink / purple / orange) in the
	# shallow swim lane, with a slight emissive so they read through fog.
	var vivid_index := 0
	for vivid in [
		[Vector2(18.6, -3.6), "#FF5E8A", "CoverCoralPink"],
		[Vector2(19.8, 4.2), "#B45CFF", "CoverCoralPurple"],
		[Vector2(24.6, -5.2), "#FF7A2F", "CoverCoralOrange"],
		[Vector2(25.8, 5.6), "#FF5E8A", "CoverCoralPink"],
		[Vector2(34.5, -6.2), "#B45CFF", "CoverCoralPurple"],
		[Vector2(37.5, 6.8), "#FF8A3D", "CoverCoralOrange"],
	]:
		var vp: Vector2 = vivid[0]
		var vivid_mat := StandardMaterial3D.new()
		vivid_mat.albedo_color = Color(String(vivid[1]))
		vivid_mat.emission_enabled = true
		vivid_mat.emission = Color(String(vivid[1]))
		vivid_mat.emission_energy_multiplier = 0.28
		vivid_mat.roughness = 0.65
		var vivid_node := MeshInstance3D.new()
		vivid_node.name = "%s%d" % [String(vivid[2]), vivid_index]
		vivid_index += 1
		vivid_node.mesh = coral_cluster
		vivid_node.position = Vector3(vp.x, get_terrain_height(vp.x, vp.y) - 0.04, vp.y)
		vivid_node.scale = Vector3.ONE * 2.15
		vivid_node.rotation_degrees = Vector3(0.0, vp.x * 17.0, 0.0)
		vivid_node.material_override = vivid_mat
		uw.add_child(vivid_node)

	for kp in [Vector2(20.0, -5.8), Vector2(23.0, 6.2), Vector2(25.0, -4.8), Vector2(27.8, -3.4), Vector2(28.0, 5.2), Vector2(33.5, 8.6), Vector2(38.0, -6.8), Vector2(41.5, 8.5)]:
		var ky := get_terrain_height(kp.x, kp.y)
		var km := MeshInstance3D.new()
		km.mesh = kelp_m
		km.position = Vector3(kp.x, ky - 0.10, kp.y)
		km.scale = Vector3(1.4, 1.35, 1.4)
		km.material_override = kelp_mat
		uw.add_child(km)
		_plant_sways.append({"node": km, "phase": kp.x * 0.7})

	# Catchable schools start in the lagoon, before the deeper reef hazards.
	for fi in 12:
		var school := fi % 3
		var spread := float(fi / 3.0) * 0.85
		var center := Vector3(13.5 + float(school) * 7.5 + spread, -1.7 - float(school) * 1.4, -1.5 + float(school) * 2.2)
		var swimmer := ReefFish.new()
		swimmer.configure(center, 0.78 + float(fi % 5) * 0.09, float(fi) * 1.43)
		uw.add_child(swimmer)
		fish.append(swimmer)

	_build_air_vent(uw)

	for j_idx in 2:
		var jpos := Vector3(42.5 + float(j_idx) * 3.5, -4.6 - float(j_idx) * 0.7, 5.8 + float(j_idx) * 1.4)
		var jr := Node3D.new()
		jr.position = jpos
		uw.add_child(jr)
		var dome := MeshInstance3D.new()
		var js := SphereMesh.new()
		js.radius = 0.24
		js.height = 0.28
		dome.mesh = js
		dome.material_override = jelly_mat
		jr.add_child(dome)
		for tx in [-0.07, 0.0, 0.07]:
			var tm := MeshInstance3D.new()
			var cm := CapsuleMesh.new()
			cm.radius = 0.016
			cm.height = 0.38
			tm.mesh = cm
			tm.position = Vector3(tx, -0.25, tx * 0.4)
			tm.material_override = jelly_mat
			jr.add_child(tm)
		_jellies.append({"node": jr, "base_y": jpos.y, "phase": float(j_idx) * 1.7})

	# Rescue Boat ~4.4m shallow dive landmark (Destination 1)
	var rb_x := GameConfig.RESCUE_BOAT_POS.x
	var rb_z := GameConfig.RESCUE_BOAT_POS.z
	var rb_y := get_terrain_height(rb_x, rb_z)
	var rescue := Node3D.new()
	rescue.name = "ShallowRescueBoat"
	rescue.position = Vector3(rb_x, rb_y + 0.68, rb_z)
	rescue.rotation_degrees = Vector3(4.0, 38.0, -9.0)
	uw.add_child(rescue)
	var rb_hull := MeshInstance3D.new()
	rb_hull.mesh = load("res://assets/models/raft_hull.tres")
	rb_hull.scale = Vector3(1.18, 1.15, 1.18)
	rb_hull.material_override = load("res://assets/materials/mat_wreck_wood.tres")
	rescue.add_child(rb_hull)
	rb_hull.create_convex_collision()
	for side in [-1.0, 1.0]:
		_add_solid_box(rescue, "RescueOrangeTrim", Vector3(0.44, 0.75, side * 1.14), Vector3(2.7, 0.12, 0.13), coral_a)
	_add_solid_box(rescue, "RescueBench", Vector3(0.2, 0.56, 0.0), Vector3(2.8, 0.16, 1.6), load("res://assets/materials/mat_wood_warm.tres"))

	# Distinct Hero Shipwreck Silhouette with wide open framed cargo doorway!
	var wx := GameConfig.HERO_WRECK_POS.x
	var wz := GameConfig.HERO_WRECK_POS.z
	var wy := _base_terrain_height(wx, wz)
	var wreck := Node3D.new()
	wreck.name = "HeroShipwreck"
	_wreck = wreck
	wreck.position = Vector3(wx, wy + 2.0, wz)
	wreck.rotation_degrees = Vector3(5.0, 56.0, -10.0)
	uw.add_child(wreck)
	_build_shipwreck_structure(wreck)


func _build_air_vent(parent: Node3D) -> void:
	_vent_source = Vector3(36.2, get_terrain_height(36.2, -1.4) + 0.28, -1.4)
	var bubble_mat := StandardMaterial3D.new()
	bubble_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bubble_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bubble_mat.albedo_color = Color(0.60, 0.94, 0.89, 0.42)
	var mesh := SphereMesh.new()
	mesh.radius = 0.087
	mesh.height = 0.174
	mesh.radial_segments = 8
	mesh.rings = 4
	for i in 16:
		var bubble := MeshInstance3D.new()
		bubble.mesh = mesh
		bubble.material_override = bubble_mat
		bubble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var start := _vent_source + Vector3(sin(float(i) * 3.0) * 0.20, 0.0, cos(float(i) * 4.0) * 0.24)
		bubble.position = start + Vector3.UP * (float(i) * 0.32)
		bubble.scale *= 0.65 + float(i % 5) * 0.13
		parent.add_child(bubble)
		_bubbles.append({"node": bubble, "speed": 0.85 + float(i % 4) * 0.13, "ox": start.x, "oy": start.y, "phase": float(i)})


func _build_shipwreck_structure(wreck: Node3D) -> void:
	var mat_hull := load("res://assets/materials/mat_wreck_wood.tres")
	var mat_trim := load("res://assets/materials/mat_wreck_trim.tres")
	var mat_bay := load("res://assets/materials/mat_wreck_bay_dark.tres")
	var mat_frame := load("res://assets/materials/mat_wreck_bay_frame.tres")
	var mat_kelp := load("res://assets/materials/mat_kelp_green.tres")
	var kelp_m := load("res://assets/models/kelp_ribbon.tres")

	var hull := MeshInstance3D.new()
	hull.mesh = load("res://assets/models/wreck_hull.tres")
	hull.material_override = mat_hull
	wreck.add_child(hull)
	hull.create_trimesh_collision()
	# Seat the gapped outer ends in sand and keep the internal swim path intact.
	for keel_x in [-4.8, 0.0, 4.6]:
		var above_sand := hull.to_global(Vector3(keel_x, -0.57, 0.0))
		var sand := get_terrain_height(above_sand.x, above_sand.z)
		if above_sand.y > sand:
			var buried := Vector3(above_sand.x, sand - 0.14, above_sand.z)
			_add_solid_mesh(self, (above_sand + buried) * 0.5,
				Vector3(2.35, above_sand.y - buried.y + 0.95, 2.15), mat_bay, GouacheMeshes.build_coastal_boulder(2), false)

	_add_solid_box(wreck, "CargoDeck", Vector3(0.2, 0.48, 0.0), Vector3(9.0, 0.28, 2.8), mat_trim)
	_add_solid_box(wreck, "Wheelhouse", Vector3(3.2, 2.10, 0.0), Vector3(3.6, 2.05, 2.9), mat_hull)
	_add_solid_box(wreck, "WheelhouseRoof", Vector3(3.2, 3.18, 0.0), Vector3(4.0, 0.20, 3.3), mat_trim)
	for wz in [-0.72, 0.72]:
		_add_solid_box(wreck, "CabinWindow", Vector3(1.36, 2.34, wz), Vector3(0.10, 0.62, 0.72), mat_bay)
	_add_solid_cyl(wreck, Vector3(4.2, 3.95, 0.0), 0.36, 1.5, mat_trim)
	_add_solid_cyl(wreck, Vector3(-3.3, 3.35, 0.0), 0.13, 4.7, mat_trim)
	_add_solid_box(wreck, "BrokenYardarm", Vector3(-3.3, 4.60, 0.0), Vector3(0.16, 0.16, 2.9), mat_trim)
	# Dot 9: cover-art wreck silhouette - tall mast with a torn pale sail.
	var wreck_mast := MeshInstance3D.new()
	wreck_mast.name = "WreckMast"
	var wreck_mast_mesh := CylinderMesh.new()
	wreck_mast_mesh.top_radius = 0.07
	wreck_mast_mesh.bottom_radius = 0.15
	wreck_mast_mesh.height = 6.4
	wreck_mast.mesh = wreck_mast_mesh
	wreck_mast.position = Vector3(-3.3, 4.55, 0.0)
	wreck_mast.rotation_degrees = Vector3(0.0, 0.0, 7.0)
	wreck_mast.material_override = mat_trim
	wreck.add_child(wreck_mast)
	var torn_sail := MeshInstance3D.new()
	torn_sail.name = "WreckTornSail"
	torn_sail.mesh = GouacheMeshes.lateen_sail()
	torn_sail.position = Vector3(-3.15, 1.15, 0.0)
	torn_sail.rotation_degrees = Vector3(0.0, 90.0, 9.0)
	torn_sail.scale = Vector3(1.15, 1.55, 1.15)
	var torn_mat := StandardMaterial3D.new()
	torn_mat.albedo_color = Color("#D8CDB4")
	torn_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	torn_mat.roughness = 0.95
	torn_sail.material_override = torn_mat
	wreck.add_child(torn_sail)
	for rail_z in [-1.32, 1.32]:
		for rail_x in [1.25, 2.2, 3.15, 4.1]:
			_add_visual_wreck_rail(wreck, Vector3(rail_x, 1.17, rail_z), Vector3(0.10, 0.92, 0.10), mat_trim)
		_add_visual_wreck_rail(wreck, Vector3(2.70, 1.59, rail_z), Vector3(3.25, 0.11, 0.12), mat_trim)

	for kp in [Vector3(-1.8, 1.82, -1.9), Vector3(1.1, 2.08, -2.0), Vector3(-3.9, 1.60, -1.4)]:
		var dk := MeshInstance3D.new()
		dk.mesh = kelp_m
		dk.position = kp
		dk.rotation_degrees = Vector3(175.0, 22.0, 10.0)
		dk.scale = Vector3(0.54, 0.44, 0.54)
		dk.material_override = mat_kelp
		wreck.add_child(dk)

	# Spacious dark cargo entrance (2.9m wide x 2.3m tall) passable smoothly in first-person swim!
	_add_solid_box(wreck, "HoldBackWall", Vector3(-0.6, 1.15, 0.05), Vector3(3.4, 2.55, 0.28), mat_bay)
	_add_solid_box(wreck, "HoldLeftWall", Vector3(-2.25, 1.15, -1.20), Vector3(0.30, 2.55, 2.5), mat_bay)
	_add_solid_box(wreck, "HoldRightWall", Vector3(1.05, 1.15, -1.20), Vector3(0.30, 2.55, 2.5), mat_bay)
	_add_solid_box(wreck, "HoldRoof", Vector3(-0.6, 2.40, -1.20), Vector3(3.6, 0.24, 2.6), mat_hull)
	_add_solid_box(wreck, "HoldFloor", Vector3(-0.6, -0.14, -1.20), Vector3(3.5, 0.22, 2.6), mat_trim)

	# Heavy protruding timber entrance doorway frame with subtle warm amber interior glow
	_add_solid_box(wreck, "DoorJambL", Vector3(-2.18, 1.15, -2.35), Vector3(0.28, 2.58, 0.34), mat_frame)
	_add_solid_box(wreck, "DoorJambR", Vector3(0.98, 1.15, -2.35), Vector3(0.28, 2.58, 0.34), mat_frame)
	_add_solid_box(wreck, "DoorLintel", Vector3(-0.6, 2.40, -2.35), Vector3(3.44, 0.28, 0.38), mat_frame)
	_add_solid_box(wreck, "DoorSill", Vector3(-0.6, -0.14, -2.35), Vector3(3.40, 0.20, 0.36), mat_frame)

	var entrance_light := OmniLight3D.new()
	entrance_light.position = Vector3(-0.6, 1.25, -1.75)
	entrance_light.light_color = Color("#E7B775")
	entrance_light.light_energy = 0.24
	entrance_light.omni_range = 2.7
	entrance_light.shadow_enabled = false
	wreck.add_child(entrance_light)

	wreck_hatch = LockedHatch.new()
	wreck_hatch.name = "LockedCargoHatch"
	wreck_hatch.position = Vector3(-0.6, 1.16, -2.18)
	wreck_hatch.configure(false)
	wreck.add_child(wreck_hatch)

	_wreck_beacon = WreckBeacon.new()
	_wreck_beacon.name = "WreckEntranceTrigger"
	_wreck_beacon.position = Vector3(-0.6, 1.0, -2.65)
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(3.4, 2.5, 3.2)
	col.shape = bs
	_wreck_beacon.add_child(col)
	_wreck_beacon.entrance_reached.connect(func(): wreck_entrance_reached.emit())
	wreck.add_child(_wreck_beacon)


func _add_visual_wreck_rail(parent: Node3D, at: Vector3, dimensions: Vector3, material: Material) -> void:
	var box := BoxMesh.new()
	box.size = dimensions
	var rail := MeshInstance3D.new()
	rail.mesh = box
	rail.position = at
	rail.material_override = material
	parent.add_child(rail)


func _build_shipwreck_core_item(wreck: Node3D) -> void:
	var core := PickupItem.new()
	core.name = "DeepSignalCore"
	core.configure_pickup("deep_signal_core", "signal_core", 1, -1.0)
	core.position = wreck.to_global(Vector3(-0.6, 0.48, -0.75))
	_items_root.add_child(core)
	world_items.append(core)


func spawn_default_world_items() -> void:
	for wi in world_items:
		if is_instance_valid(wi):
			_items_root.remove_child(wi)
			wi.queue_free()
	world_items.clear()

	# Reliable Freshwater Spring on NW Island Shore
	freshwater_spring = PickupItem.new()
	freshwater_spring.name = "FreshwaterSpring"
	var sp_y := get_terrain_height(GameConfig.FRESHWATER_SPRING_POS.x, GameConfig.FRESHWATER_SPRING_POS.z)
	freshwater_spring.position = Vector3(GameConfig.FRESHWATER_SPRING_POS.x, sp_y, GameConfig.FRESHWATER_SPRING_POS.z)
	freshwater_spring.configure_spring()
	_items_root.add_child(freshwater_spring)
	world_items.append(freshwater_spring)

	# West Ridge Island Signal Tower (Endgame repair target)
	signal_tower = PickupItem.new()
	signal_tower.name = "IslandSignalTower"
	var st_y := get_terrain_height(GameConfig.SIGNAL_TOWER_POS.x, GameConfig.SIGNAL_TOWER_POS.z)
	signal_tower.position = Vector3(GameConfig.SIGNAL_TOWER_POS.x, st_y, GameConfig.SIGNAL_TOWER_POS.z)
	signal_tower.configure_signal_tower(false)
	_items_root.add_child(signal_tower)
	world_items.append(signal_tower)

	# Beach wrack, rock outcrops, palm litter and pier salvage. Stable IDs preserve saves.
	var pickups := [
		["dw_1", "driftwood", 2, Vector3(-4.8, 0.0, 10.8), 45.0],
		["dw_2", "driftwood", 2, Vector3(-5.8, 0.0, 13.0), 45.0],
		["dw_3", "driftwood", 2, Vector3(-5.4, 0.0, -12.1), 45.0],
		["dw_4", "driftwood", 2, Vector3(-7.2, 0.0, 15.2), 45.0],
		["dw_5", "driftwood", 3, Vector3(-7.6, 0.0, -14.4), -1.0],
		["dw_6", "driftwood", 3, Vector3(-6.2, 0.0, 11.2), -1.0],
		["st_1", "stone", 2, Vector3(-22.1, 0.0, 10.2), -1.0],
		["st_2", "stone", 2, Vector3(-23.5, 0.0, 9.0), -1.0],
		["st_3", "stone", 2, Vector3(-25.0, 0.0, 11.2), -1.0],
		["st_4", "stone", 2, Vector3(-23.8, 0.0, 11.9), -1.0],
		["fb_1", "plant_fiber", 3, Vector3(-18.7, 0.0, 7.3), 45.0],
		["fb_2", "plant_fiber", 3, Vector3(-19.9, 0.0, -3.7), 45.0],
		["fb_3", "plant_fiber", 3, Vector3(-18.1, 0.0, 7.8), 45.0],
		["fb_4", "plant_fiber", 3, Vector3(-20.9, 0.0, -3.6), -1.0],
		["co_1", "coconut", 2, Vector3(-19.8, 0.0, -4.3), 50.0],
		["co_2", "coconut", 2, Vector3(-19.1, 0.0, 7.8), 50.0],
		["co_3", "coconut", 2, Vector3(-21.3, 0.0, -4.1), 50.0],
		["rb_shore_1", "rubber", 2, Vector3(-3.6, 0.0, 4.0), -1.0],
		["rb_shore_2", "rubber", 2, Vector3(4.5, 0.0, -4.5), -1.0],
		["starter_wood", "driftwood", 3, Vector3(-9.8, 0.0, 1.55), -1.0],
		["starter_stone", "stone", 1, Vector3(-8.25, 0.0, 1.35), -1.0],
		["starter_fiber", "plant_fiber", 2, Vector3(-7.15, 0.0, 1.76), -1.0],
		# Scatter wreckage on the approach to the hull. Resolve the height
		# against the seabed just like the other pickups, keeping save IDs.
		["mod_rescue", "cutter_module", 1, Vector3(21.0, 0.0, -2.0), -1.0],
		["cu_rescue_1", "copper_scrap", 3, Vector3(22.45, 0.0, -1.6), -1.0],
		["cu_rescue_2", "copper_scrap", 3, Vector3(25.6, 0.0, -2.6), -1.0],
		["rb_rescue", "rubber", 3, Vector3(24.0, 0.0, -1.62), -1.0],
		# Keep quartz in the swim lane clear of both arch pillars.
		["qz_arch_1", "quartz_crystal", 2, Vector3(27.65, 0.0, -1.05), -1.0],
		["qz_arch_2", "quartz_crystal", 2, Vector3(29.4, 0.0, 3.1), -1.0],
		["cu_arch", "copper_scrap", 2, Vector3(34.35, 0.0, -1.05), -1.0],
		["cor_arch_1", "coral_sample", 2, Vector3(27.5, 0.0, 3.8), -1.0],
	]
	for p in pickups:
		var pos: Vector3 = p[3]
		var clearance := 0.22
		match String(p[1]):
			"quartz_crystal", "coral_sample": clearance = 0.24
			"copper_scrap", "rubber": clearance = 0.09
			"cutter_module": clearance = 0.15
		var py := get_terrain_height(pos.x, pos.z) + clearance
		var it := PickupItem.new()
		it.name = "Pickup_" + String(p[0])
		it.configure_pickup(String(p[0]), String(p[1]), int(p[2]), float(p[4]))
		it.position = Vector3(pos.x, py, pos.z)
		_items_root.add_child(it)
		world_items.append(it)

	_add_starter_fixture("shelter_supplies", "Rương cứu hộ", Vector3(-10.85, 1.33, -2.35), Vector3(1.15, 0.67, 0.77))
	_add_starter_fixture("shelter_barrel", "Bình nước dự phòng", Vector3(-6.55, 2.14, -4.15), Vector3(0.82, 0.94, 0.82))
	_add_starter_fixture("pier_crate", "Thùng gỗ trên cầu tàu", Vector3(4.0, 1.32, -0.82), Vector3(0.75, 0.68, 0.75))

	var wreck := _wreck
	if wreck != null and legacy_route:
		_build_shipwreck_core_item(wreck)
	expedition.spawn_loot(_items_root, world_items)


func _add_starter_fixture(uid: String, display: String, at: Vector3, size: Vector3) -> void:
	var fixture := PickupItem.new()
	fixture.configure_fixture(uid, display, size)
	fixture.position = at
	_items_root.add_child(fixture)
	world_items.append(fixture)


func get_surface_height_for_build(x: float, z: float) -> Dictionary:
	# Returns {"y": float, "on_deck": bool} checking nearest placed foundation/floor underneath (x, z)
	var best_y := get_terrain_height(x, z)
	var on_deck := false
	for p in placed_pieces:
		if not is_instance_valid(p):
			continue
		if p.piece_id in ["foundation", "floor"]:
			var top_y := (p.global_position.y + GameConfig.FOUNDATION_DECK_Y_OFFSET_METERS) if p.piece_id == "foundation" else p.global_position.y
			if absf(p.global_position.x - x) <= 1.25 and absf(p.global_position.z - z) <= 1.25:
				if top_y >= best_y - 0.1:
					best_y = top_y
					on_deck = true
	return {"y": best_y, "on_deck": on_deck}


func compute_build_snap(piece_id: String, aim_point: Vector3, yaw_deg: float) -> Vector3:
	var g := GameConfig.BUILD_GRID_SIZE_METERS
	var gx := roundf(aim_point.x / g) * g
	var gz := roundf(aim_point.z / g) * g

	if piece_id == "foundation":
		return Vector3(gx, get_terrain_height(gx, gz), gz)
	if piece_id == "floor":
		var deck_y := get_terrain_height(gx, gz) + GameConfig.FOUNDATION_DECK_Y_OFFSET_METERS
		for p in placed_pieces:
			if is_instance_valid(p) and p.piece_id in ["foundation", "floor"]:
				var py := (p.global_position.y + GameConfig.FOUNDATION_DECK_Y_OFFSET_METERS) if p.piece_id == "foundation" else p.global_position.y
				if Vector2(p.global_position.x - gx, p.global_position.z - gz).length() <= g * 1.25:
					deck_y = py
					break
		return Vector3(gx, deck_y, gz)
	if piece_id in ["wall", "doorway"]:
		var half := g * 0.5
		var rad := deg_to_rad(yaw_deg)
		var norm := Vector3(sin(rad), 0.0, cos(rad))
		# Snap onto nearest floor/foundation edge in grid
		var ex := roundf((aim_point.x - norm.x * half) / g) * g + norm.x * half
		var ez := roundf((aim_point.z - norm.z * half) / g) * g + norm.z * half
		var surf := get_surface_height_for_build(ex - norm.x * 0.3, ez - norm.z * 0.3)
		if not bool(surf["on_deck"]):
			surf = get_surface_height_for_build(ex + norm.x * 0.3, ez + norm.z * 0.3)
		return Vector3(ex, float(surf["y"]), ez)
	if piece_id == "roof":
		var surf := get_surface_height_for_build(gx, gz)
		var base_y := float(surf["y"]) if bool(surf["on_deck"]) else (get_terrain_height(gx, gz) + GameConfig.FOUNDATION_DECK_Y_OFFSET_METERS)
		return Vector3(gx, base_y + GameConfig.WALL_HEIGHT_METERS, gz)
	if piece_id == "stairs":
		var rad := deg_to_rad(yaw_deg)
		var fwd := Vector3(sin(rad), 0.0, cos(rad))
		var sx := roundf(aim_point.x / g) * g
		var sz := roundf(aim_point.z / g) * g
		var sy := get_terrain_height(sx, sz)
		for p in placed_pieces:
			if is_instance_valid(p) and p.piece_id in ["foundation", "floor"]:
				var py := (p.global_position.y + GameConfig.FOUNDATION_DECK_Y_OFFSET_METERS) if p.piece_id == "foundation" else p.global_position.y
				if Vector2(p.global_position.x - (sx - fwd.x * g), p.global_position.z - (sz - fwd.z * g)).length() < 0.8:
					sy = py - GameConfig.FOUNDATION_DECK_Y_OFFSET_METERS
					break
		return Vector3(sx, sy, sz)
	# Functional stations snap cleanly on deck or beach sand
	var srf := get_surface_height_for_build(aim_point.x, aim_point.z)
	return Vector3(aim_point.x, float(srf["y"]), aim_point.z)


func validate_build_placement(piece_id: String, pos: Vector3, yaw_deg: float, diver_pos: Vector3, ignore_uid: String = "") -> Dictionary:
	# Buildable coastal area on island
	if piece_id in ["chest", "large_chest"] and not ExpeditionWorld.in_home_waters(pos):
		return {"ok": false, "reason": ExpeditionWorld.HOME_CHEST_REASON}
	var seabed := get_terrain_height(pos.x, pos.z)
	if piece_id == "fish_trap":
		if seabed < -7.0 or seabed > -0.28 or pos.y > -0.18:
			return {"ok": false, "reason": "Đặt bẫy trên đáy vùng nước nông (0,3–7 m)."}
	elif seabed < 0.08:
		return {"ok": false, "reason": "Đặt công trình trên cát hoặc sàn gần bờ."}

	# Avoid blocking existing starter shelter & pier boardwalk
	if piece_id != "fish_trap" and pos.x > -12.5 and pos.x < -0.5 and pos.z > -6.0 and pos.z < 1.5:
		return {"ok": false, "reason": "Tránh chèn lên cầu tàu & mái trú cũ!"}

	# Reject overlap with player capsule (allow floor/foundation beneath feet when far enough or step aside)
	if piece_id != "floor":
		var d_horiz := Vector2(diver_pos.x - pos.x, diver_pos.z - pos.z).length()
		var d_vert := absf((diver_pos.y + 0.75) - (pos.y + 0.8))
		if d_horiz < 0.90 and d_vert < 1.35:
			return {"ok": false, "reason": "Đang vướng vị trí người chơi — hãy lùi ra!"}

	# Check exact duplicate/overlapping placed piece
	for p in placed_pieces:
		if not is_instance_valid(p) or p.uid == ignore_uid:
			continue
		var dist_xz := Vector2(p.global_position.x - pos.x, p.global_position.z - pos.z).length()
		var dist_y := absf(p.global_position.y - pos.y)
		if p.piece_id == piece_id and dist_xz < 0.55 and dist_y < 0.45:
			return {"ok": false, "reason": "Vị trí này đã có mẫu tương tự!"}
		# Stations cannot overlap stations/walls
		if String(GameConfig.BUILD_PIECES[piece_id]["category"]) == "station":
			if p.is_station() and dist_xz < 1.05 and dist_y < 1.0:
				return {"ok": false, "reason": "Quá gần một trạm khác!"}
			if p.piece_id in ["wall", "doorway"] and dist_xz < 0.75 and dist_y < 1.6:
				return {"ok": false, "reason": "Bị vướng tường/cửa!"}
		elif piece_id in ["wall", "doorway"] and p.piece_id in ["wall", "doorway"]:
			if dist_xz < 0.65 and dist_y < 1.5 and absf(wrapf(p.rotation_degrees.y - yaw_deg, -90.0, 90.0)) < 15.0:
				return {"ok": false, "reason": "Đã có tường tại cạnh này!"}

	return {"ok": true, "reason": "Sẵn sàng đặt [Click] · [R] Xoay"}


func spawn_placed_piece(piece_id: String, pos: Vector3, yaw_deg: float, uid: String = "", water_stored: int = 0, water_prog: float = 0.0) -> PlacedPiece:
	var p := PlacedPiece.new()
	p.position = pos
	p.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	p.grid_yaw_deg = yaw_deg
	_placed_root.add_child(p)
	p.configure(piece_id, uid, water_stored, water_prog)
	placed_pieces.append(p)
	return p


func remove_placed_piece(piece: PlacedPiece) -> void:
	if piece == null or not is_instance_valid(piece):
		return
	placed_pieces.erase(piece)
	piece.queue_free()


func clear_placed_pieces() -> void:
	for p in placed_pieces:
		if is_instance_valid(p):
			p.queue_free()
	placed_pieces.clear()


func _make_palm_node() -> Node3D:
	var root_n := Node3D.new()
	var mat_trunk := load("res://assets/materials/mat_palm_trunk.tres")
	var mat_dark := load("res://assets/materials/mat_wood_dark.tres")
	var mat_leaf := load("res://assets/materials/mat_foliage_green.tres")
	var mat_leaf_light := load("res://assets/materials/mat_foliage_bright.tres")
	var frond_m := GouacheMeshes.island_frond()

	var col_body := StaticBody3D.new()
	col_body.collision_layer = 1
	var c_shape := CollisionShape3D.new()
	var cs := CylinderShape3D.new()
	cs.radius = 0.24
	cs.height = 4.6
	c_shape.shape = cs
	c_shape.position = Vector3(0.25, 2.3, 0.0)
	col_body.add_child(c_shape)
	root_n.add_child(col_body)

	for i in 7:
		var t := float(i) / 6.0
		var seg := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.bottom_radius = lerpf(0.24, 0.14, t)
		cm.top_radius = lerpf(0.21, 0.12, t)
		cm.height = 0.72
		cm.radial_segments = 10
		seg.mesh = cm
		seg.position = Vector3(sin(t * 1.35) * 0.88, 0.35 + float(i) * 0.66, 0.0)
		seg.rotation_degrees = Vector3(0.0, 0.0, -t * 19.0)
		seg.material_override = mat_trunk
		root_n.add_child(seg)

		var ring := MeshInstance3D.new()
		ring.visibility_range_end = 48.0
		var rm := CylinderMesh.new()
		rm.bottom_radius = cm.bottom_radius * 1.05
		rm.top_radius = cm.bottom_radius * 1.05
		rm.height = 0.05
		rm.radial_segments = 10
		ring.mesh = rm
		ring.position = seg.position - Vector3(0.0, 0.32, 0.0)
		ring.material_override = mat_dark
		root_n.add_child(ring)

	var crown := Node3D.new()
	crown.name = "PalmCrown"
	crown.position = Vector3(0.86, 4.75, 0.0)
	_plant_sways.append({"node": crown, "phase": float(_plant_sways.size()), "amplitude": 0.28})
	root_n.add_child(crown)
	var coconuts := SurfaceTool.new()
	coconuts.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 6:
		var offset := Vector3(0.26, -0.24 - 0.08 * (i % 2), 0.0).rotated(Vector3.UP, i * TAU / 6.0)
		GouacheMeshes._append_ellipsoid(coconuts, offset, Vector3(0.19, 0.24, 0.19), 7, 4)
	coconuts.generate_normals()
	var fruit := MeshInstance3D.new()
	fruit.mesh = coconuts.commit()
	fruit.visibility_range_end = 56.0
	fruit.name = "PalmCoconuts"
	var mat_coconut := StandardMaterial3D.new()
	mat_coconut.albedo_color = Color("#7A5A2E")
	mat_coconut.roughness = 0.9
	fruit.material_override = mat_coconut
	crown.add_child(fruit)
	# Dot 9: two frond tiers - upright upper crown + drooping lower skirt,
	# like the cover palms, instead of one flat ring.
	for f in 15:
		var frond := MeshInstance3D.new()
		frond.name = "PalmFrond%d" % f
		frond.mesh = frond_m
		frond.visibility_range_end = 220.0
		var lower_tier := f >= 8
		frond.rotation_degrees = Vector3(0.0, float(f) * 137.5,
			(16.0 + float(f % 3) * 7.0) if lower_tier else (-22.0 + float(f % 3) * 8.0))
		frond.scale = Vector3.ONE * ((0.92 + float(f % 4) * 0.10) if lower_tier else (0.78 + float(f % 4) * 0.09))
		frond.material_override = mat_leaf_light if f % 3 == 0 else mat_leaf
		crown.add_child(frond)
	return root_n


func _add_contact_shadow(parent: Node3D, pos: Vector3, rx: float, rz: float) -> void:
	var shad := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(rx * 2.0, rz * 2.0)
	shad.mesh = pm
	shad.position = pos
	shad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shad.material_override = load("res://assets/materials/mat_contact_shadow.tres")
	parent.add_child(shad)


func _add_solid_box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, mat: Material) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.collision_layer = 1
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	body.add_child(mi)
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	col.shape = bs
	body.add_child(col)
	parent.add_child(body)


func _add_solid_cyl(parent: Node3D, pos: Vector3, radius: float, height: float, mat: Material) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	body.collision_layer = 1
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = 10
	mi.mesh = cm
	mi.material_override = mat
	body.add_child(mi)
	var col := CollisionShape3D.new()
	var cs := CylinderShape3D.new()
	cs.radius = radius
	cs.height = height
	col.shape = cs
	body.add_child(col)
	parent.add_child(body)


func _add_solid_mesh(parent: Node3D, pos: Vector3, scl: Vector3, mat: Material, mesh_res: Mesh, with_collision: bool = true) -> void:
	var root_n := Node3D.new()
	root_n.position = pos
	root_n.scale = scl
	var mi := MeshInstance3D.new()
	mi.mesh = mesh_res
	mi.material_override = mat
	root_n.add_child(mi)
	parent.add_child(root_n)
	if with_collision:
		mi.create_convex_collision()


func _add_sloped_ramp_z(parent: Node3D, a: Vector3, b: Vector3, width_x: float, thick: float) -> void:
	var d := b - a
	var dz := b.z - a.z
	var pitch_x := atan2(d.y, -dz)
	var body := StaticBody3D.new()
	body.position = (a + b) * 0.5
	body.rotation.x = pitch_x
	body.collision_layer = 1
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(width_x, thick, d.length() + 0.16)
	col.shape = bs
	body.add_child(col)
	parent.add_child(body)


func _add_sloped_ramp(parent: Node3D, a: Vector3, b: Vector3, width_z: float, thick: float, mat: Material) -> void:
	var d := b - a
	var length := Vector2(d.x, d.z).length()
	var horiz := length
	var pitch := atan2(d.y, horiz)
	var body := StaticBody3D.new()
	body.position = (a + b) * 0.5
	body.rotation.z = pitch
	body.collision_layer = 1
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(d.length() + 0.14, thick, width_z)
	mi.mesh = bm
	mi.material_override = mat
	body.add_child(mi)
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = bm.size
	col.shape = bs
	body.add_child(col)
	parent.add_child(body)


func _build_outer_terrain() -> void:
	var e := GameConfig.WORLD_EDGE
	for bounds in [Rect2(-e, -e, e - 42.0, e * 2.0), Rect2(85.4, -e, e - 85.4, e * 2.0),
			Rect2(-42.0, -e, 127.4, e - 44.0), Rect2(-42.0, 42.8, 127.4, e - 42.8)]:
		_build_terrain_patch(bounds)


func _build_terrain_patch(bounds: Rect2) -> void:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cols := ceili(bounds.size.x / 4.2)
	var rows := ceili(bounds.size.y / 4.2)
	for x_index in cols + 1:
		var x := lerpf(bounds.position.x, bounds.end.x, float(x_index) / cols)
		for z_index in rows + 1:
			var z := lerpf(bounds.position.y, bounds.end.y, float(z_index) / rows)
			var y := get_terrain_height(x, z)
			mesh.set_color(_terrain_color(x, y, z))
			mesh.add_vertex(Vector3(x, y, z))
	var stride := rows + 1
	for i in cols:
		for j in rows:
			var a := i * stride + j
			for index in [a, a + stride, a + stride + 1, a, a + stride + 1, a + 1]:
				mesh.add_index(index)
	mesh.generate_normals()
	var terrain := MeshInstance3D.new()
	terrain.name = "ArchipelagoSeabed"
	terrain.mesh = mesh.commit()
	terrain.material_override = load("res://assets/materials/mat_terrain.tres")
	add_child(terrain)
	terrain.create_trimesh_collision()


func _build_marine_snow() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_marine_snow = CPUParticles3D.new()
	_marine_snow.amount = 54
	_marine_snow.lifetime = 4.5
	_marine_snow.preprocess = 1.3
	_marine_snow.local_coords = false
	_marine_snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_marine_snow.emission_box_extents = Vector3(5.5, 3.5, 5.5)
	_marine_snow.gravity = Vector3(0.025, -0.08, 0.015)
	_marine_snow.scale_amount_min = 0.35
	_marine_snow.scale_amount_max = 1.0
	var quad := QuadMesh.new()
	quad.size = Vector2(0.026, 0.026)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.albedo_color = Color(0.62, 0.82, 0.81, 0.32)
	quad.material = material
	_marine_snow.mesh = quad
	_marine_snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marine_snow.emitting = false
	_marine_snow.visible = false
	add_child(_marine_snow)
