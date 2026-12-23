extends SceneTree

var _failures: Array[String] = []
var _total: int = 0
var _passed: int = 0
var _skipped: int = 0
var _inject_defect: bool = false


func _init() -> void:
	SaveManager.configure_test_run("collision_probe")
	SaveManager.delete_save()
	_inject_defect = OS.get_cmdline_user_args().has("--inject-defect")
	call_deferred("_run")


func _record(ok: bool, label: String, detail: String) -> void:
	_total += 1
	if ok:
		_passed += 1
		print("[PASS] %s | %s" % [label, detail])
	else:
		_failures.append("%s (%s)" % [label, detail])
		printerr("[FAIL] %s | %s" % [label, detail])


func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	var main := packed.instantiate() as MainScene
	root.add_child(main)
	await _step(6)

	var d := main.diver
	var w := main.world
	d.autosave_enabled = false

	print("=== BASELINE COLLISION PROBE (inject_defect=%s) ===" % str(_inject_defect))

	# 1. Tall Shore Boulder (-5.2, -7.8) & Low Beach Rock (-14.0, -0.5)
	var tall_b := Vector3(-5.2, w.get_terrain_height(-5.2, -7.8) + 0.20, -7.8)
	await _probe_pass_through(d, "TallShoreBoulder_Walk", tall_b + Vector3(-2.6, 0.0, 0.0), tall_b + Vector3(1.2, 0.0, 0.0), false, false, 28)
	var b_pos := Vector3(-14.0, w.get_terrain_height(-14.0, -0.5) + 0.15, -0.5)
	await _probe_seam_walk(d, "LowBeachStone_ClimbOver", b_pos + Vector3(-1.6, 0.0, 0.0), b_pos + Vector3(1.4, 0.0, 0.0), false, 60)

	# 2. Beach Shelter Back Wall (-8.8, -5.35) - Sprint straight north (-Z) and diagonal (-X,-Z)
	var sh_wall := Vector3(-8.8, 1.10, -5.35)
	await _probe_pass_through(d, "ShelterBackWall_SprintStraight", Vector3(-8.8, 1.10, -3.5), sh_wall + Vector3(0.0, 0.0, -1.2), true, false, 45)
	await _probe_pass_through(d, "ShelterBackWall_SprintDiag", Vector3(-7.0, 1.10, -3.5), Vector3(-10.0, 1.10, -6.5), true, false, 45)

	# 3. Stairs + Pier + Veranda Seam Crossing (walk + sprint)
	await _probe_seam_walk(d, "ShelterStairs_Walk", Vector3(-8.2, 0.45, 0.6), Vector3(-8.2, 1.15, -1.7), false, 90)
	await _probe_seam_walk(d, "PierRampToDeck_Sprint", Vector3(-4.8, w.get_terrain_height(-4.8, 0.0) + 0.15, 0.0), Vector3(11.0, 1.10, 0.0), true, 140)
	await _probe_seam_walk(d, "VerandaToPierSeam_Walk", Vector3(-6.2, 1.08, -2.5), Vector3(2.0, 1.08, 0.0), false, 110)

	# 4. Reef Rock Arch Pillar & Crown vs Open Arch Tunnel
	var arch_pillar := Vector3(30.8, w.get_terrain_height(31.0, 1.5) + 1.0, -4.2)
	await _probe_pass_through(d, "ReefArchPillar_Swim", arch_pillar + Vector3(-3.0, 0.0, 0.0), arch_pillar + Vector3(1.5, 0.0, 0.0), false, true, 70)
	await _probe_pass_through(d, "ReefArchCrown_FastSwim", Vector3(26.5, w.get_terrain_height(31.0, 1.5) + 5.2, 1.5), Vector3(35.0, w.get_terrain_height(31.0, 1.5) + 5.2, 1.5), true, true, 70)
	await _probe_entrance(d, "ReefArchTunnel_SwimThrough", Vector3(25.5, -5.8, 1.5), Vector3(36.0, -6.5, 1.5), 140)

	# 5. Hero Shipwreck Solid Starboard Hull - Fast Swim diagonal into hull
	var wreck := w.get_node("UnderwaterReefAndWreck/HeroShipwreck") as Node3D
	var hull_solid_side := wreck.to_global(Vector3(-1.0, 1.0, 2.8))
	var hull_start := wreck.to_global(Vector3(-3.5, 1.0, 6.2))
	await _probe_pass_through(d, "ShipwreckHull_FastSwimDiag", hull_start, hull_solid_side - wreck.global_basis.z * 3.0, true, true, 75)

	# 6. Locked vs Cut Cargo Hatch Collision & Entrance
	var door_outside := wreck.to_global(Vector3(-0.6, 0.9, -4.5))
	var door_inside := wreck.to_global(Vector3(-0.6, 0.9, -1.0))
	if w.wreck_hatch != null:
		w.wreck_hatch.set_cut_open(false)
	await _step(2)
	await _probe_pass_through(d, "ShipwreckLockedHatch_FastSwim", door_outside, door_inside, true, true, 65)

	if w.wreck_hatch != null:
		w.wreck_hatch.set_cut_open(true)
	await _step(2)
	await _probe_entrance(d, "ShipwreckDoorway_SwimIn", door_outside, door_inside, 80)

	# 7. Player Modular House Collision (Pre-Save + Post-Load)
	var base_xz := Vector2(-12.0, 7.2)
	var f0 := w.compute_build_snap("foundation", Vector3(base_xz.x, 0.0, base_xz.y), 0.0)
	var _p_found := w.spawn_placed_piece("foundation", f0, 0.0)
	var deck_y := f0.y + GameConfig.FOUNDATION_DECK_Y_OFFSET_METERS
	var p_wall := w.spawn_placed_piece("wall", Vector3(f0.x, deck_y, f0.z - 1.2), 0.0)
	var _p_door := w.spawn_placed_piece("doorway", Vector3(f0.x + 1.2, deck_y, f0.z), 90.0)
	var _p_roof := w.spawn_placed_piece("roof", Vector3(f0.x, deck_y + GameConfig.WALL_HEIGHT_METERS, f0.z), 0.0)
	var _p_stairs := w.spawn_placed_piece("stairs", Vector3(f0.x, f0.y, f0.z + 2.4), 0.0)
	await _step(4)

	if _inject_defect and p_wall != null:
		_disable_collisions_recursive(p_wall)
		await _step(2)

	var stairs_start := Vector3(f0.x, w.get_terrain_height(f0.x, f0.z + 4.0) + 0.12, f0.z + 4.0)
	await _probe_seam_walk(d, "ModularHouseStairs_PreSave_Walk", stairs_start, Vector3(f0.x, deck_y + 0.1, f0.z), false, 80)
	await _probe_pass_through(d, "ModularHouseWall_PreSave_SprintStraight", Vector3(f0.x, deck_y + 0.1, f0.z), Vector3(f0.x, deck_y + 0.1, f0.z - 2.4), true, false, 45)
	await _probe_pass_through(d, "ModularHouseWall_PreSave_SprintDiag", Vector3(f0.x + 0.6, deck_y + 0.1, f0.z + 0.2), Vector3(f0.x - 0.8, deck_y + 0.1, f0.z - 2.4), true, false, 45)
	await _probe_entrance(d, "ModularHouseDoorway_PreSave_WalkThrough", Vector3(f0.x - 0.3, deck_y + 0.1, f0.z), Vector3(f0.x + 2.2, deck_y + 0.1, f0.z), 70)

	# Save -> Full Scene Reload -> Test Reloaded House Collision
	if not _inject_defect:
		var saved_dict := d.serialize_all()
		_record(SaveManager.save_state(saved_dict), "SaveBeforeReload", "isolated_test_save")
		main.queue_free()
		await _step(4)

		var main2 := packed.instantiate() as MainScene
		root.add_child(main2)
		await _step(6)
		var d2 := main2.diver
		d2.autosave_enabled = false
		d2.deserialize_all(SaveManager.load_state())
		await _step(4)

		await _probe_seam_walk(d2, "ModularHouseStairs_PostLoad_Walk", stairs_start, Vector3(f0.x, deck_y + 0.1, f0.z), false, 80)
		await _probe_pass_through(d2, "ModularHouseWall_PostLoad_SprintStraight", Vector3(f0.x, deck_y + 0.1, f0.z), Vector3(f0.x, deck_y + 0.1, f0.z - 2.4), true, false, 45)
		await _probe_pass_through(d2, "ModularHouseWall_PostLoad_SprintDiag", Vector3(f0.x + 0.6, deck_y + 0.1, f0.z + 0.2), Vector3(f0.x - 0.8, deck_y + 0.1, f0.z - 2.4), true, false, 45)
		await _probe_entrance(d2, "ModularHouseDoorway_PostLoad_WalkThrough", Vector3(f0.x - 0.3, deck_y + 0.1, f0.z), Vector3(f0.x + 2.2, deck_y + 0.1, f0.z), 70)
		main2.queue_free()
	else:
		main.queue_free()

	await process_frame
	SaveManager.cleanup_test_run("collision_probe")
	print("COLLISION_PROBE_SUMMARY: total=%d passed=%d failed=%d skipped=%d" % [_total, _passed, _failures.size(), _skipped])
	if _failures.is_empty():
		print("ALL_COLLISION_PROBES_PASSED (%d/%d)" % [_passed, _total])
		quit(0)
	else:
		printerr("COLLISION_FAILURES: ", _failures)
		quit(1)


func _disable_collisions_recursive(node: Node) -> void:
	for ch in node.get_children():
		if ch is CollisionShape3D:
			(ch as CollisionShape3D).disabled = true
		elif ch is CollisionObject3D:
			(ch as CollisionObject3D).collision_layer = 0
		_disable_collisions_recursive(ch)


func _probe_pass_through(d: FirstPersonDiver, label: String, start_p: Vector3, target_p: Vector3, sprint: bool, swim: bool, frames: int) -> void:
	d.global_position = start_p
	d.velocity = Vector3.ZERO
	await _step(4)
	var dir := (target_p - start_p).normalized()
	d.rotation.y = atan2(-dir.x, -dir.z)
	if swim:
		d.pitch = clampf(atan2(dir.y, Vector2(dir.x, dir.z).length()), -1.2, 1.2)
		d.head_pivot.rotation.x = d.pitch
	else:
		d.pitch = 0.0
		d.head_pivot.rotation.x = 0.0

	if sprint:
		Input.action_press("sprint")
	Input.action_press("move_forward")
	var start_dist := d.global_position.distance_to(target_p)
	for _i in frames:
		await physics_frame
	Input.action_release("move_forward")
	if sprint:
		Input.action_release("sprint")
	var end_dist := d.global_position.distance_to(target_p)
	var passed_through := end_dist < 1.2 or d.global_position.distance_to(start_p) > start_dist + 0.3
	_record(
		not passed_through,
		label,
		"%s | start=%s -> end=%s (dist_to_target=%.2f)" % [
			"PASS_THROUGH_BUG" if passed_through else "BLOCKED_OK",
			str(start_p.snapped(Vector3.ONE * 0.1)), str(d.global_position.snapped(Vector3.ONE * 0.1)), end_dist
		]
	)


func _probe_seam_walk(d: FirstPersonDiver, label: String, start_p: Vector3, target_p: Vector3, sprint: bool, frames: int) -> void:
	d.global_position = start_p
	d.velocity = Vector3.ZERO
	await _step(6)
	var flat := Vector2(target_p.x - start_p.x, target_p.z - start_p.z)
	d.rotation.y = atan2(-flat.x, -flat.y)
	d.pitch = 0.0
	d.head_pivot.rotation.x = 0.0
	if sprint:
		Input.action_press("sprint")
	Input.action_press("move_forward")
	for _i in frames:
		if Vector2(target_p.x - d.global_position.x, target_p.z - d.global_position.z).length() < 0.7:
			break
		await physics_frame
	Input.action_release("move_forward")
	if sprint:
		Input.action_release("sprint")
	var rem := Vector2(target_p.x - d.global_position.x, target_p.z - d.global_position.z).length()
	var ok := rem < 1.2
	_record(
		ok,
		label,
		"%s | end=%s (rem_horiz=%.2f)" % [
			"TRAVERSED_OK" if ok else "STUCK_OR_BLOCKED",
			str(d.global_position.snapped(Vector3.ONE * 0.1)), rem
		]
	)


func _probe_entrance(d: FirstPersonDiver, label: String, start_p: Vector3, inside_p: Vector3, frames: int) -> void:
	d.global_position = start_p
	d.velocity = Vector3.ZERO
	await _step(4)
	var dir := (inside_p - start_p).normalized()
	d.rotation.y = atan2(-dir.x, -dir.z)
	d.pitch = clampf(atan2(dir.y, Vector2(dir.x, dir.z).length()), -1.2, 1.2)
	d.head_pivot.rotation.x = d.pitch
	Input.action_press("move_forward")
	for _i in frames:
		if Vector2(d.global_position.x - inside_p.x, d.global_position.z - inside_p.z).length() < 0.8:
			break
		await physics_frame
	Input.action_release("move_forward")
	var rem := Vector2(d.global_position.x - inside_p.x, d.global_position.z - inside_p.z).length()
	var ok := rem < 1.2
	_record(
		ok,
		label,
		"%s | end=%s (rem=%.2f)" % [
			"ENTERED_OK" if ok else "DOOR_BLOCKED_BUG",
			str(d.global_position.snapped(Vector3.ONE * 0.1)), rem
		]
	)


func _step(n: int) -> void:
	for _i in n:
		await physics_frame
		await process_frame
