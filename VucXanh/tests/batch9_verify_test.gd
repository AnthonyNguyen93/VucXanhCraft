extends SceneTree

## Batch 9 verify (Nam feedback 23/12): in-game graphics raised toward the
## cover art - red/white lighthouse with sweeping beam on a rocky hill,
## two-tier curved palms, unmistakable shark, cover opening composition
## (thatched hut, pier, orange-sail raft, puffy clouds), vivid coral,
## more sun beams, wreck mast/torn sail, fish school.

var _passed := 0
var _failed := 0


func _init() -> void:
	call_deferred("_run")


func _count_named(node: Node, node_name: String) -> int:
	# Godot auto-renames duplicate sibling names (@Name@2), count by prefix.
	var total := 1 if String(node.name).trim_prefix("@").begins_with(node_name) else 0
	for child in node.get_children():
		total += _count_named(child, node_name)
	return total


func _find_named(node: Node, node_name: String) -> Node:
	if String(node.name).trim_prefix("@").begins_with(node_name):
		return node
	for child in node.get_children():
		var found := _find_named(child, node_name)
		if found != null:
			return found
	return null


func _run() -> void:
	SaveManager.configure_test_run("batch9_suite")
	SaveManager.delete_save()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as MainScene
	root.add_child(main)
	main.start_new_game()
	main.hud.dismiss_quest_board()
	var world := main.world
	var diver := main.diver
	diver.autosave_enabled = false
	await physics_frame

	# 1. Lighthouse: five alternating red/white stripes, roof, lamp, beam.
	var tower := world.signal_tower
	_check(tower != null, "Signal tower (lighthouse) exists")
	var stripe_colors: Array[Color] = []
	for i in 5:
		var stripe := _find_named(tower, "LighthouseStripe%d" % i) as MeshInstance3D
		_check(stripe != null, "Lighthouse stripe %d exists" % i)
		if stripe != null:
			stripe_colors.append((stripe.material_override as StandardMaterial3D).albedo_color)
	_check(stripe_colors.size() == 5 and stripe_colors[0].r > 0.85 and stripe_colors[1].r > 0.6 and stripe_colors[1].g < 0.35,
		"Lighthouse stripes alternate white/red like the cover (%s)" % str(stripe_colors))
	var roof := _find_named(tower, "LighthouseRoof") as MeshInstance3D
	_check(roof != null and (roof.material_override as StandardMaterial3D).albedo_color.g < 0.35,
		"Lighthouse has a red roof")
	_check(_find_named(tower, "LighthouseLamp") != null and _find_named(tower, "LighthouseGallery") != null,
		"Lighthouse lamp room + gallery exist")
	_check(_count_named(tower, "LighthouseBeamCone") == 2, "Lighthouse has two opposite beam cones")
	var beam := _find_named(tower, "LighthouseBeam") as Node3D
	var beam_yaw_before := beam.rotation.y
	await process_frame
	await process_frame
	_check(not is_equal_approx(beam.rotation.y, beam_yaw_before), "Lighthouse beam sweeps (rotates over time)")
	tower.set_tower_repaired(true)
	var cone := _find_named(tower, "LighthouseBeamCone") as MeshInstance3D
	_check((cone.material_override as StandardMaterial3D).albedo_color.a > 0.25,
		"Repaired lighthouse beam is brighter")
	tower.set_tower_repaired(false)
	_check(_count_named(world, "LighthouseRockHill") >= 4, "Rocky hill boulders sit under the lighthouse")
	_check(tower.global_position.y + 7.4 > 9.0, "Lighthouse top is high above the beach (visible landmark)")

	# 2. Palms: curved trunk crown, two frond tiers, coconuts, cover palms.
	_check(_count_named(world, "CoverPalm") >= 4, "Extra cover framing palms around spawn/shelter")
	_check(_count_named(world, "PalmFrond") >= 90, "Palms have two-tier fronds (15 per palm, %d total)" % _count_named(world, "PalmFrond"))
	_check(_count_named(world, "PalmCoconuts") >= 6, "Palms carry coconut clusters")
	_check(_count_named(world, "PalmCrown") >= 6, "Palm crowns exist")

	# 3. Shark silhouette: long body, tall dorsal, wide pectorals, colours.
	var shark_node := WildlifeArt.build("shark")
	root.add_child(shark_node)
	var shark_aabb := shark_node.mesh.get_aabb()
	_check(shark_aabb.size.x > 3.6, "Shark body+tail is long (%.2f m)" % shark_aabb.size.x)
	_check(shark_aabb.size.y > 1.5, "Shark dorsal-to-belly height reads clearly (%.2f m)" % shark_aabb.size.y)
	_check(shark_aabb.size.z > 2.0, "Shark pectoral span is wide (%.2f m)" % shark_aabb.size.z)
	var arrays := shark_node.mesh.surface_get_arrays(0)
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var has_white := false
	var has_dark_eye := false
	var has_grey_back := false
	for c in colors:
		if c.r > 0.9 and c.g > 0.9 and c.b > 0.85:
			has_white = true
		if c.r < 0.10 and c.g < 0.13:
			has_dark_eye = true
		if c.b > 0.35 and c.b > c.r + 0.12:
			has_grey_back = true
	_check(has_white and has_dark_eye and has_grey_back, "Shark has white belly/teeth, dark eyes, grey-blue back")
	shark_node.queue_free()

	# 4. Opening composition: hut roof, pier, raft, clouds.
	_check(_count_named(world, "ShelterThatchedRoof") == 2, "Beach hut has a thatched gable roof")
	_check(_find_named(world, "BeachShelter") != null and _find_named(world, "WoodenPier") != null,
		"Hut and wooden pier exist in the opening view")
	_check(_find_named(world, "MooredSailRaft") != null, "Orange-sail raft is moored by the pier")
	_check(_count_named(world, "CoverCloud") >= 4, "Puffy white cover clouds over the bay")

	# 5. Underwater: vivid coral, sun beams, wreck mast/sail, fish school.
	_check(_count_named(world, "CoverCoralPink") >= 2 and _count_named(world, "CoverCoralPurple") >= 2
		and _count_named(world, "CoverCoralOrange") >= 2, "Pink/purple/orange cover coral in the swim lane")
	_check(_count_named(world, "SunBeam") >= 6, "Six sun beams stream through the water")
	_check(_find_named(world, "WreckMast") != null and _find_named(world, "WreckTornSail") != null,
		"Hero wreck has a tall mast and torn sail silhouette")
	_check(world.fish.size() >= 12, "Fish school swims in the lagoon (%d fish)" % world.fish.size())

	SaveManager.cleanup_test_run("batch9_suite")
	print("BATCH9_SUMMARY: passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("PASS: ", label)
	else:
		_failed += 1
		print("FAIL: ", label)
