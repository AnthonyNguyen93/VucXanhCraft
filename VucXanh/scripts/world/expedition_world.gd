class_name ExpeditionWorld
extends Node3D

const DOCK := Vector3(9.0, 0.22, 5.5)
# The site centres are used for terrain and exploration. Dive outside the
# ceiling/deck so a vertical descent reaches the actual swim lane.
const CAVE_ENTRY := Vector2(156.0, 48.0)
const CAVE_CORE := Vector2(186.0, 49.0)
const CAVE_START := 160.0
const CAVE_SECTIONS := 8
const CAVE_STEP := 4.0
const CAVE_SPAN := 4.65
const REEF_VENT := Vector3(96.0, -20.2, 28.0)
const COASTAL_CHART := "coastal_wreck_chart"
const COASTAL_SUPPLIES := "coastal_wreck_supplies"
const SUPPLIES := {"iron_scrap": 3, "rubber": 2, "battery": 1}
const HOME_CHEST_REASON := "Rương kho chính chỉ đặt tại Vịnh Trú Ẩn · Dùng Khoang bè [K] khi đi đảo xa."
const MAP_CELL := 15.0
const SITE_NAMES := {
	"home": "Vịnh Trú Ẩn", "survey": "Đảo Đông Bắc", "observatory": "Đảo Đá Nam",
	"reef": "Rạn Ngoài", "freighter": "Tàu Hàng", "cave": "Hang Ngầm",
	"north_skerry": "Đảo Bụi Sim", "south_skerry": "Bãi Đá Nam",
}
const SITES := {
	"home": Vector2(-14.0, 0.0), "survey": GameConfig.NORTHEAST_ISLAND,
	"observatory": GameConfig.SOUTH_ISLAND, "reef": GameConfig.OUTER_REEF,
	"freighter": Vector2(131.0, 23.0), "cave": Vector2(169.0, 45.0),
	"north_skerry": GameConfig.NORTHERN_SKERRY, "south_skerry": GameConfig.SOUTHERN_SKERRY,
}
var world: IslandReefWorld
var raft_unlocked := false
var piloting := false
var cargo := InventoryContainer.new(GameConfig.RAFT_SLOT_COUNT, 9999.0, true)
var charts: Dictionary = {}
var explored: Dictionary = {}
var buoys: Array[Vector3] = []
var caches: Array[ExpeditionMarker] = []
var deposits: Dictionary = {}
var wildlife: Dictionary = {}
var thermal_hatch: LockedHatch
var return_hatch: LockedHatch
var pressure_blueprint: ExpeditionMarker
var clock := 190.0
var _raft_marker: ExpeditionMarker
var _coastal_markers: Array[ExpeditionMarker] = []
var _predator: ExpeditionMarker
var _predator_home := Vector3(99.0, -17.1, 24.0)
enum PredatorState { PATROL, WARN, CHASE, RETREAT }

var _predator_state := PredatorState.PATROL
var _predator_hold := 0.0
var _warn_left := 0.0
var _predator_material: StandardMaterial3D
var _bait: MeshInstance3D
var _bait_left := 0.0
var cave_vent: Vector3
var _cave_vent_wait := 0.0
var _vent_wait := 0.0
var _raft_speed := 0.0
var _wreck := Node3D.new()


static func seabed(x: float, z: float) -> float:
	var point := Vector2(x, z)
	var east := smoothstep(61.0, 190.0, x)
	var deep := -12.0 - east * 50.0 + sin(z * 0.068) * 1.6 + cos(x * 0.081) * 1.5
	var reef := -22.0 - 0.4 * sin(z * 0.3)
	deep = lerpf(deep, reef, 1.0 - smoothstep(9.0, 26.0, point.distance_to(GameConfig.OUTER_REEF)))
	var wreck_distance := point.distance_to(Vector2(131.0, 23.0))
	deep = lerpf(deep, -35.0, 1.0 - smoothstep(10.0, 22.0, wreck_distance))
	var cave_center := Vector2(169.0, 45.0)
	var cave := -51.8 - 0.19 * maxf(x - 161.0, 0.0)
	deep = lerpf(deep, cave, 1.0 - smoothstep(15.0, 30.0, point.distance_to(cave_center)))
	for island: Vector2 in [GameConfig.NORTHERN_SKERRY, GameConfig.SOUTHERN_SKERRY]:
		deep = _island_height(point, island, deep, 1.0, 5.0)
	deep = _island_height(point, GameConfig.NORTHEAST_ISLAND, deep, 1.95, 12.0)
	deep = _island_height(point, GameConfig.SOUTH_ISLAND, deep, 1.82, 9.0)
	return deep


static func _island_height(point: Vector2, center: Vector2, deep: float, width: float, summit: float) -> float:
	var offset := (point - center) / width
	var d := Vector2(offset.x, offset.y * 1.13).length()
	if d >= 48.0:
		return deep
	var variation := sin(offset.x * 0.38) * cos(offset.y * 0.33) * (0.9 if width > 1.0 else 0.0)
	var land := lerpf(summit + variation, -1.2, smoothstep(2.0, 23.0, d)) - smoothstep(23.0, 34.0, d) * 6.0
	return lerpf(deep, land, 1.0 - smoothstep(31.0, 48.0, d))


func _ready() -> void:
	_build_island(GameConfig.NORTHEAST_ISLAND, "survey_journal", "[E] Đọc nhật ký khảo sát", Color("#D79A61"))
	_build_island(GameConfig.SOUTH_ISLAND, "observatory_blueprint", "[E] Đọc bản vẽ đài quan trắc", Color("#77BDB7"))
	_plant_terrain(GameConfig.NORTHERN_SKERRY, 12, 1.0)
	_plant_terrain(GameConfig.SOUTHERN_SKERRY, 10, 1.0)
	_plant_terrain(GameConfig.WESTERN_FOREST, 24, 1.33)
	_build_deposits()
	_build_freighter()
	_build_caves()
	_build_reef()
	_build_outer_fish()
	_build_wildlife()
	_build_coastal_wreck_markers()
	_prop_marker("pier_mooring_post", "[E] Kéo Bè buồm về bến", Vector3(10.7, 1.36, 1.10), Color("#9E734F"), Vector3(0.22, 0.72, 0.24))
	_raft_marker = _marker(world._dock_raft, "sail_raft", "[E] Lái bè · [K] Khoang hàng", Vector3(0.0, 0.90, 0.0), Vector3(2.1, 0.85, 3.0))
	reset()


func _build_island(center: Vector2, id: String, prompt: String, tint: Color) -> void:
	var at := Vector3(center.x, world.get_terrain_height(center.x, center.y), center.y)
	var wood: Material = load("res://assets/materials/mat_wood_planks.tres")
	_plant_terrain(center, 26, 1.8)
	world._add_solid_box(self, "StationDeck", at + Vector3(0.9, 0.10, 0.0), Vector3(5.4, 0.28, 4.0), wood)
	world._add_solid_box(self, "WeatheredCanopy", at + Vector3(0.9, 2.4, 0.0), Vector3(5.3, 0.20, 4.0), _paint(tint))
	for x in [-1.45, 3.25]:
		for z in [-1.77, 1.77]:
			world._add_solid_box(self, "CanopyPost", at + Vector3(x, 1.05, z), Vector3(0.17, 2.65, 0.17), wood)
	_prop_marker(id, prompt, at + Vector3(0.9, 0.90, 0.0), tint, Vector3(0.68, 0.32, 0.48))


func _plant_terrain(center: Vector2, count: int, spread: float) -> void:
	var stone: Material = load("res://assets/materials/mat_coastal_stone.tres")
	var boulders := [GouacheMeshes.build_coastal_boulder(1), GouacheMeshes.build_coastal_boulder(2), GouacheMeshes.build_coastal_boulder(3)]
	for i in count:
		var a := i * 2.39
		var ring := sqrt(float(i + 2) / float(count + 1)) * 20.0 * spread
		var p := center + Vector2(cos(a), sin(a)) * ring
		var y := world.get_terrain_height(p.x, p.y)
		if y <= 0.35:
			continue
		if i % 5 == 0:
			world._add_solid_mesh(self, Vector3(p.x, y + 0.05, p.y), Vector3(2.1, 1.5, 1.7), stone, boulders[i % 3])
		else:
			var palm := world._make_palm_node()
			palm.position = Vector3(p.x, y, p.y)
			palm.rotation.y = a
			palm.scale *= 0.73 + float(i % 5) * 0.12
			add_child(palm)


func _build_deposits() -> void:
	var wood := [Vector2(-19, 10.2), Vector2(-22, 13), Vector2(-27, 15), Vector2(-29, 11), Vector2(-38, 23), Vector2(-41, 18), Vector2(-51, -11), Vector2(-55, -15)]
	var palms := [Vector2(-17, 5), Vector2(-22, 4), Vector2(-24, 7), Vector2(-28, 17), Vector2(-33, 19), Vector2(-38, 16), Vector2(-54, 17), Vector2(-58, 19)]
	var rocks := [Vector2(-19.2, -6.6), Vector2(-24, -11), Vector2(-26, -11.7), Vector2(-29, -14), Vector2(-31, -17), Vector2(-45, -16), Vector2(-47, -19), Vector2(-50, -20)]
	for i in wood.size():
		_deposit("home_wood_%d" % i, "Thân gỗ dạt", "axe", 1, 3, {"driftwood": 3, "resin": 1}, wood[i], Color("#856043"))
		_deposit("home_palm_%d" % i, "Bụi cọ", "axe", 1, 2, {"plant_fiber": 4}, palms[i], Color("#648E44"))
		_deposit("home_rock_%d" % i, "Đá ven bờ", "pick", 1, 3, {"stone": 2, "flint": 2}, rocks[i], Color("#727B7C"))
	for i in 5:
		_deposit("salvage_%d" % i, "Thùng xác thuyền", "axe", 1, 4, {"hardwood": 3, "iron_scrap": 3, "resin": 1, "rubber": 1},
			GameConfig.NORTHEAST_ISLAND + Vector2(-12.0 + 5.6 * i, 10.5), Color("#AA714A"))
		_deposit("ironwood_%d" % i, "Gỗ già", "axe", 2, 4, {"hardwood": 5, "resin": 3},
			GameConfig.NORTHEAST_ISLAND + Vector2(-12.0 + 5.6 * i, -9.0), Color("#754533"))
		_deposit("copper_%d" % i, "Mạch đồng", "pick", 1, 3, {"copper_scrap": 3},
			Vector2(65.0 + i * 5.0, 16.0 + cos(i) * 3.0), Color("#AD7B59"))
		_deposit("quartz_%d" % i, "Mạch thạch anh", "pick", 1, 3, {"quartz_crystal": 3},
			Vector2(74.0 + i * 5.2, 31.0 + sin(i) * 3.0), Color("#7BA7A3"))
		_deposit("coral_%d" % i, "San hô và rong", "knife", 1, 2, {"coral_sample": 2, "plant_fiber": 2},
			Vector2(88.0 + i * 2.5, 21.0 + sin(i) * 4.0), Color("#D87562"))
	for i in 3:
		_deposit("deep_titan_%d" % i, "Quặng Titan", "pick", 2, 5, {"titanium": 2},
			Vector2(173.5 + 5.0 * i, 41.0), Color("#8A7ABB"))
		_deposit("deep_crystal_%d" % i, "Tinh thể sâu", "pick", 2, 4, {"deep_crystal": 2},
			Vector2(170.0 + 4.5 * i, 49.5), Color("#46B9BE"))


func _deposit(id: String, label: String, tool: String, tier: int, hp: int, loot: Dictionary, at: Vector2, tint: Color) -> void:
	var node := HarvestNode.new()
	node.setup(id, label, tool, tier, hp, loot, tint)
	node.position = Vector3(at.x, world.get_terrain_height(at.x, at.y) + 0.03, at.y)
	node.rotation.y = sin(at.x * 0.8) * 2.0
	add_child(node)
	deposits[id] = node


func _build_freighter() -> void:
	_wreck.position = Vector3(131.0, -35.8, 23.0)
	_wreck.rotation = Vector3(0.0, -0.34, 0.12)
	add_child(_wreck)
	var steel: Material = load("res://assets/materials/mat_wreck_trim.tres")
	var dark: Material = load("res://assets/materials/mat_wreck_bay_dark.tres")
	world._add_solid_box(_wreck, "Keel", Vector3(0, 0.34, 0), Vector3(9.0, 0.8, 17.0), steel)
	var hull := MeshInstance3D.new()
	hull.mesh = GouacheMeshes.build_wreck_hull(16.7, 4.8, 1.75)
	hull.rotation.y = PI / 2.0
	hull.position.y = 0.42
	hull.material_override = steel
	_wreck.add_child(hull)
	world._add_solid_box(_wreck, "CollapsedDeck", Vector3(0, 4.4, 0), Vector3(9.2, 0.58, 17.0), steel)
	for side in [-1.0, 1.0]:
		world._add_solid_box(_wreck, "Hull", Vector3(side * 4.1, 2.21, 0), Vector3(0.9, 4.6, 17.0), dark)
		for end in [-1.0, 1.0]:
			world._add_solid_box(_wreck, "Bulkhead", Vector3(side * 2.78, 1.9, end * 8.0), Vector3(2.66, 2.36, 0.64), steel)
		for i in 4:
			world._add_solid_box(_wreck, "Rib", Vector3(side * 3.48, 1.4, -6 + 4.0 * i), Vector3(0.22, 2.5, 0.24), steel)
	for end in [-1.0, 1.0]:
		world._add_solid_box(_wreck, "Lintel", Vector3(0, 3.67, end * 8.0), Vector3(8.25, 1.22, 0.64), dark)
		world._add_solid_box(_wreck, "Sill", Vector3(0, 0.48, end * 8.0), Vector3(2.95, 0.49, 0.64), dark)
	thermal_hatch = _hatch(8.0, "thermal_cutter")
	return_hatch = _hatch(-8.0, "inside")
	pressure_blueprint = _prop_marker("pressure_blueprint", "[E] Lấy bản vẽ chịu áp suất", _wreck.to_global(Vector3(0.8, 1.55, -4.5)), Color("#60C1C6"), Vector3(0.66, 0.34, 0.47))
	world._add_solid_box(_wreck, "CargoCrates", Vector3(2.5, 1.17, -2.5), Vector3(1.12, 0.85, 1.8), dark)


func _hatch(z: float, gear: String) -> LockedHatch:
	var hatch := LockedHatch.new()
	hatch.position = Vector3(0.0, 1.82, z)
	hatch.required_gear = gear
	hatch.configure()
	_wreck.add_child(hatch)
	return hatch


func knows_site(site: String) -> bool:
	if explored.has(cell_at(SITES[site])):
		return true
	match site:
		"survey", "observatory": return raft_unlocked or charts.has(COASTAL_CHART)
		"freighter": return charts.has("survey_journal")
		"cave": return charts.has("pressure_blueprint")
	return false


func approach(site: String) -> Vector2:
	match site:
		"cave": return CAVE_ENTRY
		"freighter":
			var outside := _wreck.to_global(Vector3(0.0, 2.4, 11.0))
			return Vector2(outside.x, outside.z)
		_: return SITES[site]


func inside_cave(eye: Vector3) -> bool:
	var end := CAVE_START + (CAVE_SECTIONS - 1) * CAVE_STEP
	return eye.x >= CAVE_START - CAVE_SPAN / 2 and eye.x <= end + CAVE_SPAN / 2 and absf(eye.z - 45.0) < 7.5 \
		and eye.y < world.get_terrain_height(eye.x, eye.z) + 3.6


func inside_freighter(at: Vector3) -> bool:
	var local := _wreck.to_local(at)
	return absf(local.z) < 7.8 and absf(local.x) < 3.7 and local.y > 0.4 and local.y < 4.26


func _build_caves() -> void:
	var basalt: Material = load("res://assets/materials/mat_wreck_bay_dark.tres")
	for i in CAVE_SECTIONS:
		var x := CAVE_START + CAVE_STEP * i
		var top := world.get_terrain_height(x, 45.0) + 4.9
		world._add_solid_box(self, "CaveCeiling", Vector3(x, top, 45.0 + sin(i) * 0.45), Vector3(CAVE_SPAN, 3.2 + absf(cos(i)), 15.0), basalt)
		for side in [-1.0, 1.0]:
			world._add_solid_box(self, "CaveWall", Vector3(x, top - 3.05, 45.0 + side * (7.5 + cos(i) * 0.5)),
				Vector3(4.45, 7.3, 2.45), basalt)
		if i in [2, 3, 4, 5, 6]:
			world._add_solid_box(self, "CaveSpine", Vector3(x, top - 3.05, 45.0), Vector3(4.42, 7.3, 2.0), basalt)
	var crystal_mat := _paint(Color("#58CFC0"), true)
	for i in 9:
		var x := 158.5 + 3.45 * i
		var z := 45.0 + (-6.1 if i % 2 == 0 else 6.0)
		var base := Vector3(x, world.get_terrain_height(x, z) + 0.58, z)
		for cluster_index in 3:
			var crystal := MeshInstance3D.new()
			var shape := CylinderMesh.new()
			shape.top_radius = 0.02
			shape.bottom_radius = 0.12 + 0.035 * cluster_index
			shape.height = 0.45 + 0.23 * cluster_index
			shape.radial_segments = 5
			crystal.mesh = shape
			crystal.position = base + Vector3(0.2 * cluster_index, 0.11 * cluster_index, 0.20 * sin(cluster_index))
			crystal.rotation.z = 0.28 * (cluster_index - 1)
			crystal.material_override = crystal_mat
			add_child(crystal)
	cave_vent = _ground(Vector2(165.8, 47.7)) + Vector3.UP * 1.05
	_build_vent_bubbles(cave_vent, 8, 1.70)
	var left_note := _ground(Vector2(186.5, 41.0)) + Vector3.UP * 0.48
	_prop_marker("cave_survey_note", "[E] Đọc ghi chép cuối cùng", left_note, Color("#B79DE4"), Vector3(0.47, 0.30, 0.42))
	var end_floor := world.get_terrain_height(186.0, 49.0)
	world._add_solid_box(self, "CorePedestal", Vector3(186.0, end_floor + 0.29, 49.0), Vector3(1.4, 0.6, 1.4), basalt)


func _build_reef() -> void:
	var stone: Material = load("res://assets/materials/mat_wreck_trim.tres")
	for i in 9:
		var x := 85.0 + i * 2.6
		var z := 24.0 + sin(i * 2.1) * 5.0
		world._add_solid_box(self, "ReefCover", Vector3(x, world.get_terrain_height(x, z) + 0.6, z), Vector3(1.9, 3.6, 2.8), stone)
	var predator_mesh := SphereMesh.new()
	predator_mesh.radius = 0.5
	predator_mesh.height = 1.70
	predator_mesh.radial_segments = 10
	predator_mesh.rings = 6
	_predator = _marker(self, "predator", "", _predator_home, Vector3(1.6, 0.6, 0.7))
	var body := MeshInstance3D.new()
	body.mesh = predator_mesh
	body.rotation.z = PI / 2.0
	body.scale = Vector3(0.55, 1.2, 0.72)
	_predator_material = _paint(Color("#406677"))
	body.material_override = _predator_material
	_predator.add_child(body)
	for offset in [Vector3(-0.65, 0, 0), Vector3(0.03, 0.23, 0)]:
		var fin := MeshInstance3D.new()
		var fin_mesh := PrismMesh.new()
		fin_mesh.size = Vector3(0.46, 0.63, 0.13)
		fin.mesh = fin_mesh
		fin.material_override = body.material_override
		fin.position = offset
		_predator.add_child(fin)
	for i in 4:
		var node := MeshInstance3D.new()
		var jelly := SphereMesh.new()
		jelly.radius = 0.38
		jelly.height = 0.43
		node.mesh = jelly
		node.material_override = _paint(Color("#B774AD"), true)
		node.position = Vector3(90.3 + i * 3.35, -18.8 + sin(i) * 0.6, 33.2 + cos(i) * 2.0)
		add_child(node)
		for leg in 4:
			var strand := MeshInstance3D.new()
			var cord := CylinderMesh.new()
			cord.height = 0.56
			cord.top_radius = 0.025
			cord.bottom_radius = 0.01
			strand.mesh = cord
			strand.position = Vector3(0.18 * cos(leg * TAU / 4), -0.34, 0.18 * sin(leg * TAU / 4))
			strand.material_override = node.material_override
			node.add_child(strand)
		world._jellies.append({"node": node, "base_y": node.position.y, "phase": float(i)})
	_build_vent_bubbles(REEF_VENT, 13, 3.4)


func _build_vent_bubbles(center: Vector3, count: int, travel: float) -> void:
	for i in count:
		var bubble := MeshInstance3D.new()
		var shape := SphereMesh.new()
		shape.radius = 0.05 + (i % 4) * 0.025
		shape.height = shape.radius * 2.0
		bubble.mesh = shape
		bubble.material_override = _paint(Color("#82D9D3"), true)
		bubble.position = center + Vector3(cos(i) * 0.3, -float(i) * travel / count, sin(i) * 0.29)
		add_child(bubble)
		world._bubbles.append({"node": bubble, "speed": 0.54, "phase": float(i), "ox": bubble.position.x, "oy": center.y - travel, "top": center.y + travel})


func _build_outer_fish() -> void:
	var schools := [
		Vector3(91.5, -14.6, 37.0), Vector3(42.0, -4.8, 158.0),
		Vector3(126.0, -8.0, -78.0), Vector3(93.0, -7.0, -82.0),
		Vector3(166.0, -16.0, 80.0), Vector3(-93.0, -5.5, 26.0),
		Vector3(GameConfig.NORTHEAST_ISLAND.x - 42.0, -8.0, GameConfig.NORTHEAST_ISLAND.y - 20.0),
		Vector3(GameConfig.NORTHEAST_ISLAND.x + 38.0, -7.0, GameConfig.NORTHEAST_ISLAND.y + 21.0),
		Vector3(GameConfig.SOUTH_ISLAND.x + 43.0, -9.0, GameConfig.SOUTH_ISLAND.y - 16.0),
		Vector3(GameConfig.SOUTH_ISLAND.x - 36.0, -7.0, GameConfig.SOUTH_ISLAND.y + 18.0),
	]
	for school: Vector3 in schools:
		for index in 5:
			var swimmer := ReefFish.new()
			var at: Vector3 = school + Vector3(index * 0.62, sin(index) * 0.40, cos(index) * 1.10)
			at.y = maxf(at.y, _raft_depth(at) + 0.72)
			swimmer.configure(at, 0.72 + index * 0.07, index * 1.40)
			add_child(swimmer)
			world.fish.append(swimmer)


func spawn_loot(parent: Node3D, items: Array[PickupItem]) -> void:
	var entries := [
		["freighter_cell", "battery", 2, _wreck.to_global(Vector3(-1.15, 1.1, -2.5))],
		["freighter_parts", "components", 3, _wreck.to_global(Vector3(1.0, 1.05, -3.1))],
		["deep_signal_core", "signal_core", 1, _ground(CAVE_CORE) + Vector3.UP * 0.72],
		["survey_fruit", "coconut", 2, _ground(GameConfig.NORTHEAST_ISLAND + Vector2(-6, 2))],
		["survey_rocks", "stone", 3, _ground(GameConfig.NORTHEAST_ISLAND + Vector2(5, -1))],
		["observatory_water", "clean_water", 2, _ground(GameConfig.SOUTH_ISLAND + Vector2(3, -3))],
		["cave_left_crystal", "deep_crystal", 1, _ground(Vector2(185.0, 42.25))],
		["reef_rubber", "rubber", 2, _ground(Vector2(91, 29))],
		["outer_reef_rubber", "rubber", 3, _ground(Vector2(102, 32))],
		["shallow_recon_rubber", "rubber", 2, _ground(Vector2(47.9, 3.6))],
	]
	for entry in entries:
		if world.legacy_route and entry[1] == "signal_core":
			continue
		var item := PickupItem.new()
		item.configure_pickup(entry[0], entry[1], entry[2], -1.0)
		item.position = entry[3]
		parent.add_child(item)
		items.append(item)


func _ground(at: Vector2) -> Vector3:
	return Vector3(at.x, world.get_terrain_height(at.x, at.y) + 0.33, at.y)


func _marker(parent: Node3D, id: String, prompt: String, at: Vector3, size: Vector3) -> ExpeditionMarker:
	var marker := ExpeditionMarker.new()
	marker.setup(id, prompt, size)
	marker.name = id
	marker.position = at
	parent.add_child(marker)
	return marker


func _prop_marker(id: String, prompt: String, at: Vector3, tint: Color, size: Vector3) -> ExpeditionMarker:
	var marker := _marker(self, id, prompt, at, size)
	var model := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	model.mesh = box
	model.material_override = _paint(tint, true)
	marker.add_child(model)
	return marker


func _paint(tint: Color, emissive: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.emission_enabled = emissive
	mat.emission = tint * 0.48
	return mat


func reset() -> void:
	for cache in caches:
		if is_instance_valid(cache):
			cache.queue_free()
	caches.clear()
	for buoy in get_tree().get_nodes_in_group("expedition_buoys"):
		if is_ancestor_of(buoy):
			buoy.queue_free()
	buoys.clear()
	cargo = InventoryContainer.new(GameConfig.RAFT_SLOT_COUNT, 9999.0, true)
	charts.clear()
	explored.clear()
	reveal(Vector3(-15.4, 0.0, 3.2))
	clock = 190.0
	_vent_wait = 0.0
	_cave_vent_wait = 0.0
	_predator_hold = 0.0
	_warn_left = 0.0
	_set_predator_state(PredatorState.PATROL)
	_predator.position = _predator_home
	_bait_left = 0.0
	if is_instance_valid(_bait):
		_bait.queue_free()
		_bait = null
	piloting = false
	_raft_speed = 0.0
	world._dock_raft.position = DOCK
	world._dock_raft.rotation_degrees = Vector3(0.0, -56.0, 0.0)
	set_raft(false)
	thermal_hatch.set_cut_open(false)
	return_hatch.set_cut_open(false)
	for deposit: HarvestNode in deposits.values():
		deposit.set_health(deposit.max_health)
	for animal: WildlifeAnimal in wildlife.values():
		animal.reset()


func daylight() -> float:
	return smoothstep(-0.28, 0.45, sin(clock / GameConfig.DAY_SECONDS * TAU))


func boarding_target(hit: Object) -> ExpeditionMarker:
	# From the water the first body hit can be the hull or the deck.
	# Keep that actual line of sight instead of reaching through nearby walls.
	if hit is StaticBody3D and world._dock_raft.is_ancestor_of(hit):
		return _raft_marker
	return null


func set_raft(enabled: bool) -> void:
	raft_unlocked = enabled
	_raft_marker.prompt = "[E] Lái bè · [K] Khoang hàng" if enabled else "Bè chưa sẵn sàng · Chế Bè buồm tại Bàn chế tạo"


func sail(delta: float, input: Vector2, diver: FirstPersonDiver) -> void:
	var raft := world._dock_raft
	var yaw := raft.rotation.y - input.x * delta * 1.4
	var speed_target := (-input.y * 9.7) if input.y < 0.0 else (-input.y * 3.4)
	_raft_speed = move_toward(_raft_speed, speed_target, 5.0 * delta)
	var forward := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var displacement := forward * _raft_speed * delta
	var edge := GameConfig.WORLD_EDGE - 3.0
	var next := (raft.position + displacement).clamp(Vector3(-edge, DOCK.y, -edge), Vector3(edge, DOCK.y, edge))
	var bow := forward * (1.70 if _raft_speed >= 0.0 else -1.70)
	var beam := forward.cross(Vector3.UP) * 0.83
	var old_yaw := raft.rotation.y
	if _raft_has_clearance(next, bow, beam):
		raft.position = next
		raft.rotation = Vector3(0.0, yaw, 0.0)
	else:
		var at := next + bow
		var gradient := Vector3(_raft_depth(at + Vector3.RIGHT) - _raft_depth(at - Vector3.RIGHT), 0.0,
			_raft_depth(at + Vector3.BACK) - _raft_depth(at - Vector3.BACK))
		if gradient.length_squared() > 0.0001:
			var tangent_shift := displacement.slide(gradient.normalized()) * 0.67
			var slide := (raft.position + tangent_shift).clamp(Vector3(-edge, DOCK.y, -edge), Vector3(edge, DOCK.y, edge))
			if _raft_has_clearance(slide, bow, beam, _raft_max_height(raft.position, bow, beam)):
				raft.position = slide
		# At the shore, allow turning the hull to point back out to water.
		if _raft_max_height(raft.position, bow, beam) <= _raft_max_height(raft.position, bow.rotated(Vector3.UP, old_yaw - yaw), beam.rotated(Vector3.UP, old_yaw - yaw)) + 0.02:
			raft.rotation = Vector3(0.0, yaw, 0.0)
		_raft_speed *= 0.45
	# Stand clear of the lateen sail. Follow the turn the hull actually made
	# (it can be blocked at shore) while keeping the player's free-look angle.
	diver.rotation.y += angle_difference(old_yaw, raft.rotation.y)
	diver.global_position = raft.to_global(Vector3(0.56, 0.38, 0.45))
	diver.velocity = Vector3.ZERO


func _raft_depth(at: Vector3) -> float:
	return world.get_terrain_height(at.x, at.z)


func _raft_max_height(center: Vector3, bow: Vector3, beam: Vector3) -> float:
	return maxf(_raft_depth(center + bow), maxf(_raft_depth(center + bow - beam), _raft_depth(center + bow + beam)))


func _raft_has_clearance(center: Vector3, bow: Vector3, beam: Vector3, previous_height: float = -0.30) -> bool:
	return _raft_max_height(center, bow, beam) <= maxf(-0.30, previous_height - 0.005)


func leave_raft(diver: FirstPersonDiver) -> void:
	piloting = false
	_raft_speed = 0.0
	diver.global_position = world._dock_raft.to_global(Vector3(0.50, 0.36, 0.64))
	diver.velocity = Vector3.ZERO


func can_recall_raft() -> bool:
	var offset := world._dock_raft.position - DOCK
	return raft_unlocked and Vector2(offset.x, offset.z).length() > 18.0


func recall_raft() -> bool:
	if not can_recall_raft():
		return false
	# Saves from before the cargo restriction may contain a quest core in the raft.
	var cores := cargo.count_item("signal_core")
	if cores > 0:
		var recovery := InventoryContainer.new(GameConfig.BAG_SLOT_COUNT, 9999.0, true)
		recovery.add_item("signal_core", cores)
		cargo.remove_item("signal_core", cores)
		drop_cache(world._dock_raft.position, recovery, true)
	piloting = false
	_raft_speed = 0.0
	world._dock_raft.position = DOCK
	world._dock_raft.rotation_degrees = Vector3(0.0, -56.0, 0.0)
	return true


static func in_home_waters(at: Vector3) -> bool:
	var center: Vector2 = SITES["home"]
	return Vector2(at.x, at.z).distance_squared_to(center) <= GameConfig.HOME_WATERS_RADIUS * GameConfig.HOME_WATERS_RADIUS


func reveal(at: Vector3) -> void:
	var cell := cell_at(Vector2(at.x, at.z))
	for x in range(-1, 2):
		for z in range(-1, 2):
			explored[cell + Vector2i(x, z)] = true


static func cell_at(at: Vector2) -> Vector2i:
	return Vector2i(floori(at.x / MAP_CELL), floori(at.y / MAP_CELL))


func step(delta: float, diver: FirstPersonDiver) -> void:
	clock = fposmod(clock + delta, GameConfig.DAY_SECONDS)
	reveal(diver.global_position)
	for deposit: HarvestNode in deposits.values():
		deposit.step(delta)
	_vent_wait = maxf(0.0, _vent_wait - delta)
	var eye := diver.head_pivot.global_position
	if diver.is_submerged and _vent_wait <= 0.0:
		var offset := eye - REEF_VENT
		if Vector2(offset.x, offset.z).length() < 1.4 and absf(offset.y) < 1.8 and diver.take_vent_air(27.0):
			_vent_wait = 25.0
	_cave_vent_wait = maxf(0.0, _cave_vent_wait - delta)
	if diver.is_submerged and _cave_vent_wait <= 0.0 and eye.distance_to(cave_vent) < 1.6:
		if diver.take_vent_air(18.0):
			_cave_vent_wait = 34.0
	_update_predator(delta, diver, eye)
	for animal: WildlifeAnimal in wildlife.values():
		animal.tick(delta, diver, world)


func vent_cooldown(point: Vector2) -> float:
	if point == GameConfig.HOME_VENT_POS:
		return world._vent_refill_cooldown
	if point == Vector2(REEF_VENT.x, REEF_VENT.z):
		return _vent_wait
	return _cave_vent_wait


func active_bait() -> Variant:
	return _bait.position if is_instance_valid(_bait) and _bait_left > 0.0 else null


func _update_predator(delta: float, diver: FirstPersonDiver, eye: Vector3) -> void:
	_predator_hold = maxf(0.0, _predator_hold - delta)
	_bait_left = maxf(0.0, _bait_left - delta)
	if _bait_left <= 0.0 and is_instance_valid(_bait):
		_bait.queue_free()
		_bait = null
	var patrol := _predator_home + Vector3(cos(clock * 0.43) * 7.8, sin(clock * 0.35) * 1.3, sin(clock * 0.43) * 4.4)
	if is_instance_valid(_bait) and _bait.position.distance_to(_predator_home) < 23.0 and _predator_hold <= 0.0 and _predator_has_sight(_bait.position):
		_set_predator_state(PredatorState.RETREAT)
		_move_predator(_bait.position, 3.6 * delta)
		return

	var gap := eye.distance_to(_predator.position)
	var detect := _predator_hold <= 0.0 and diver.is_submerged and eye.distance_to(_predator_home) < 22.0
	detect = detect and gap < (14.0 if diver.torch_lit else 5.2) and _predator_has_sight(eye)
	if not detect:
		if _predator_state == PredatorState.CHASE:
			_predator_hold = maxf(_predator_hold, 1.7)
		_set_predator_state(PredatorState.RETREAT if _predator_hold > 0.0 else PredatorState.PATROL)
		_move_predator(patrol, 2.0 * delta)
		return

	if _predator_state in [PredatorState.PATROL, PredatorState.RETREAT]:
		_set_predator_state(PredatorState.WARN)
		_warn_left = 1.1
		diver.sound_cue.emit("predator")
		diver.status_toast.emit("Cá săn mồi sắp lao tới · Núp, tắt đèn [F] hoặc thả mồi [Q].")
	if _predator_state == PredatorState.WARN:
		_move_predator(eye, 0.0)
		_warn_left -= delta
		if _warn_left <= 0.0:
			_set_predator_state(PredatorState.CHASE)
		return
	_move_predator(eye, 4.3 * delta)
	if gap < 0.95:
		_predator_hold = 2.3
		_set_predator_state(PredatorState.RETREAT)
		diver.apply_predator_bite(eye - _predator.position)


func _predator_has_sight(at: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(_predator.position, at, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _move_predator(target: Vector3, distance: float) -> void:
	var toward := target - _predator.position
	if toward.length_squared() > 0.0001:
		_predator.rotation.y = atan2(-toward.z, toward.x)
		_predator.position = _predator.position.move_toward(target, distance)


func _set_predator_state(state: int) -> void:
	_predator_state = state
	if _predator_material:
		_predator_material.albedo_color = Color("#BD694E") if state in [PredatorState.WARN, PredatorState.CHASE] else Color("#406677")


func drop_bait(at: Vector3) -> void:
	if is_instance_valid(_bait):
		_bait.queue_free()
	_bait = MeshInstance3D.new()
	_bait.mesh = GouacheMeshes.reef_fish()
	_bait.scale = Vector3.ONE * 0.7
	_bait.position = Vector3(at.x, minf(-0.35, maxf(_raft_depth(at) + 0.20, at.y)), at.z)
	add_child(_bait)
	_bait_left = 10.0


func repel_predator(away: Vector3) -> void:
	_predator_hold = 8.0
	_set_predator_state(PredatorState.RETREAT)
	_predator.position += away.normalized() * 3.2


func deploy_buoy(at: Vector3) -> void:
	buoys.append(at)
	var buoy := _prop_marker("nav_buoy", "Phao %d · Xem bản đồ [M]" % buoys.size(), at, Color("#F1AA68"), Vector3(0.32, 0.65, 0.32))
	buoy.add_to_group("expedition_buoys")


func drop_cache(at: Vector3, items: InventoryContainer, priority: bool = false) -> void:
	var location := Vector3(at.x, maxf(0.32, world.get_terrain_height(at.x, at.z) + 0.27), at.z) if priority else (Vector3(at.x, 0.23, at.z) if at.y < 0.0 else at)
	# A single death can leave both the core and a bag at the same spot.
	# Separate older overlapping saves here too, when load_state restores them.
	var step := Vector3.RIGHT if location.x < 0 else Vector3.LEFT
	for i in caches.size():
		if not caches.any(func(other: ExpeditionMarker) -> bool: return location.distance_to(other.position) < 0.9):
			break
		location += step
		location.y = maxf(location.y, world.get_terrain_height(location.x, location.z) + 0.27)
	var prompt := "[E] Thu hồi Lõi tín hiệu" if priority else "[E] Lấy lại túi đồ trôi"
	var tint := Color("#F3E078") if priority else Color("#E4A874")
	var cache := _prop_marker("recovery", prompt, location, tint, Vector3(0.62, 0.46, 0.52))
	cache.set_meta("storage", items)
	cache.set_meta("priority", priority)
	caches.append(cache)
	if priority:
		reveal(location)


func _build_coastal_wreck_markers() -> void:
	var wreck := world._wreck
	_coastal_markers.append(_prop_marker(COASTAL_SUPPLIES, "[E] Thu hồi hộp vật tư",
		wreck.to_global(Vector3(-1.25, 0.56, -0.65)), Color("#D79A61"), Vector3(0.56, 0.39, 0.46)))
	_coastal_markers.append(_prop_marker(COASTAL_CHART, "[E] Đọc hải đồ thuyền trưởng",
		wreck.to_global(Vector3(0.20, 0.71, -1.0)), Color("#86DECC"), Vector3(0.50, 0.27, 0.42)))
	set_coastal_markers(false, false)


func set_coastal_markers(enabled: bool, supplies_taken: bool) -> void:
	for marker in _coastal_markers:
		marker.visible = enabled
		marker.collision_layer = 8 if enabled else 0
		if marker.marker_id == COASTAL_SUPPLIES:
			marker.prompt = "Hộp vật tư đã thu hồi" if supplies_taken else "[E] Thu hồi hộp vật tư"


func save_state() -> Dictionary:
	var chart_cells: Array = []
	for cell: Vector2i in explored:
		chart_cells.append([cell.x, cell.y])
	var points: Array = []
	for point in buoys:
		points.append(_pack(point))
	var bags: Array = []
	for cache in caches:
		var contents := cache.get_meta("storage") as InventoryContainer
		if not contents.is_empty_all():
			bags.append({"at": _pack(cache.position), "items": contents.to_array(), "priority": cache.get_meta("priority", false)})
	var nodes := {}
	for id: String in deposits:
		var node := deposits[id] as HarvestNode
		if node.health != node.max_health:
			nodes[id] = [node.health, maxf(0.0, node._rest)]
	var animals := {}
	for id: String in wildlife:
		var record := (wildlife[id] as WildlifeAnimal).save_record()
		if not record.is_empty():
			animals[id] = record
	return {"clock": clock, "charts": charts.duplicate(), "explored": chart_cells, "buoys": points, "caches": bags, "nodes": nodes, "wildlife": animals,
		"thermal_open": thermal_hatch.is_cut, "return_open": return_hatch.is_cut, "cargo": cargo.to_array(),
		"raft_position": _pack(world._dock_raft.position), "raft_yaw": world._dock_raft.rotation.y, "piloting": piloting}


func load_state(state: Dictionary, has_raft: bool) -> void:
	reset()
	clock = float(state.get("clock", clock))
	charts = (state.get("charts", {}) as Dictionary).duplicate()
	for cell in state.get("explored", []):
		explored[Vector2i(int(cell[0]), int(cell[1]))] = true
	for point in state.get("buoys", []):
		deploy_buoy(_unpack(point))
	for entry in state.get("caches", []):
		var box := InventoryContainer.new(GameConfig.BAG_SLOT_COUNT, 9999.0, true)
		box.from_array(entry["items"])
		drop_cache(_unpack(entry["at"]), box, bool(entry.get("priority", false)))
	for id in state.get("nodes", {}):
		if deposits.has(id):
			var node := deposits[id] as HarvestNode
			node.set_health(int(state["nodes"][id][0]))
			node._rest = float(state["nodes"][id][1])
	for id: String in state.get("wildlife", {}):
		if wildlife.has(id):
			var animal := wildlife[id] as WildlifeAnimal
			animal.load_record(state["wildlife"][id])
			# Pre-fix saves may place a live swimmer below its movement clearance.
			if not animal.on_land() and animal.health > 0:
				var lower := WildlifeAnimal.swim_floor(animal.species, _raft_depth(animal.position))
				var upper := -float(animal.spec["min_depth"])
				if lower > upper:
					animal.position = animal.home
				else:
					animal.position.y = clampf(animal.position.y, lower, upper)
	thermal_hatch.set_cut_open(bool(state.get("thermal_open", false)))
	return_hatch.set_cut_open(bool(state.get("return_open", false)))
	cargo.from_array(state.get("cargo", []))
	set_raft(has_raft)
	if has_raft:
		world._dock_raft.position = _unpack(state.get("raft_position", _pack(DOCK)))
		world._dock_raft.rotation = Vector3(0.0, float(state.get("raft_yaw", deg_to_rad(-56.0))), 0.0)
		piloting = bool(state.get("piloting", false))


static func _pack(at: Vector3) -> Array:
	return [at.x, at.y, at.z]


static func _unpack(at: Array) -> Vector3:
	return Vector3(float(at[0]), float(at[1]), float(at[2]))


func _build_wildlife() -> void:
	_spawn_group("boar_home", "boar", Vector3(-59.0, 0.0, 8.0), 3, 4.5)
	_spawn_group("boar_south", "boar", Vector3(GameConfig.SOUTH_ISLAND.x - 15.0, 0.0, GameConfig.SOUTH_ISLAND.y + 8.0), 2, 5.0)
	_spawn_group("deer_north", "deer", Vector3(GameConfig.NORTHEAST_ISLAND.x - 13.0, 0.0, GameConfig.NORTHEAST_ISLAND.y - 14.0), 3, 4.0)
	_spawn_group("deer_skerry", "deer", Vector3(GameConfig.NORTHERN_SKERRY.x - 6.0, 0.0, GameConfig.NORTHERN_SKERRY.y - 7.0), 2, 3.0)
	_spawn_group("squid_outer", "squid", Vector3(103.0, -13.5, 44.0), 3, 5.0)
	_spawn_group("squid_south", "squid", Vector3(GameConfig.SOUTH_ISLAND.x + 31.0, -14.0, GameConfig.SOUTH_ISLAND.y - 43.0), 3, 6.0)
	_spawn_group("octopus_wreck", "octopus", Vector3(147.0, -30.0, 41.0), 2, 5.0)
	_spawn_group("octopus_north", "octopus", Vector3(GameConfig.NORTHEAST_ISLAND.x - 46.0, -19.0, GameConfig.NORTHEAST_ISLAND.y + 29.0), 2, 5.0)
	_spawn_group("shark_channel", "shark", Vector3(120.0, -18.0, 74.0), 1, 0.0)
	_spawn_group("shark_south", "shark", Vector3(GameConfig.SOUTH_ISLAND.x + 14.0, -22.0, GameConfig.SOUTH_ISLAND.y - 68.0), 1, 0.0)
	_spawn_group("shark_north", "shark", Vector3(GameConfig.NORTHEAST_ISLAND.x - 82.0, -22.0, GameConfig.NORTHEAST_ISLAND.y + 20.0), 1, 0.0)


# Keep the original uid even when a shoal has to move away from a sandbank.
func _swim_spawn(kind: String, center: Vector3) -> Vector3:
	var upper := -float(WildlifeAnimal.SPECIES[kind]["min_depth"])
	for ring in 10:
		for spoke in (1 if ring == 0 else 12):
			var point := center + Vector3.RIGHT.rotated(Vector3.UP, spoke * TAU / 12.0) * ring * 3.0
			var lower := WildlifeAnimal.swim_floor(kind, _raft_depth(point))
			if lower <= upper - 0.15:
				point.y = clampf(point.y, lower, upper)
				return point
	return Vector3.INF


func _spawn_group(group: String, species: String, center: Vector3, count: int, spread: float) -> void:
	var spec: Dictionary = WildlifeAnimal.SPECIES[species]
	var land := bool(spec.get("land", false))
	for i in count:
		var phase := float(i) * 2.4
		var pos := center + Vector3(cos(phase) * spread, 0.0, sin(phase) * spread)
		if land:
			var floor_y := _raft_depth(pos)
			if floor_y <= 0.65:
				continue
			pos.y = floor_y
		else:
			pos = _swim_spawn(species, pos)
			if not pos.is_finite():
				continue
		var animal := WildlifeAnimal.new()
		var id := "%s_%d" % [group, i]
		animal.configure(id, species, pos, phase)
		add_child(animal)
		wildlife[id] = animal
