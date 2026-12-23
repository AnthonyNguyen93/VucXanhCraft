extends SceneTree

var _failures: Array[String] = []
var _total: int = 0
var _passed: int = 0
var _skipped: int = 0


func _init() -> void:
	SaveManager.configure_test_run("windowed_verify")
	SaveManager.delete_save()
	call_deferred("_run")


func _check(cond: bool, msg: String) -> void:
	_total += 1
	if cond:
		_passed += 1
		print("[PASS] ", msg)
	else:
		_failures.append(msg)
		printerr("[FAIL] ", msg)


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	DisplayServer.window_set_title("VỰC XANH — Windowed GPU Verification")
	if "--software-renderer" in OS.get_cmdline_user_args():
		root.scaling_3d_scale = 0.50

	var gpu_name := RenderingServer.get_video_adapter_name()
	print("WINDOWED_ENV: gpu='%s' size=%s" % [gpu_name, str(DisplayServer.window_get_size())])
	_check(DisplayServer.window_get_size() == Vector2i(1280, 720), "Window configured at 1280x720")

	var packed := load("res://scenes/main.tscn") as PackedScene
	var main := packed.instantiate() as MainScene
	root.add_child(main)
	await _step(10)

	var d := main.diver
	var w := main.world
	main.hud.hide_title_screen()
	d.set_paused(false)
	d.autosave_enabled = false
	await _step(4)

	# Render check in real Forward+ window
	var frame_img := root.get_texture().get_image()
	_check(frame_img != null and not frame_img.is_empty() and frame_img.get_width() == 1280 and frame_img.get_height() == 720, "Window renders valid 1280x720 image")

	# Build player modular house & stations + save state
	var f0 := w.compute_build_snap("foundation", Vector3(-12.0, 0.0, 7.2), 0.0)
	var deck_y := f0.y + GameConfig.FOUNDATION_DECK_Y_OFFSET_METERS
	w.spawn_placed_piece("foundation", f0, 0.0)
	w.spawn_placed_piece("wall", Vector3(f0.x, deck_y, f0.z - 1.2), 0.0)
	w.spawn_placed_piece("doorway", Vector3(f0.x + 1.2, deck_y, f0.z), 90.0)
	w.spawn_placed_piece("roof", Vector3(f0.x, deck_y + GameConfig.WALL_HEIGHT_METERS, f0.z), 0.0)
	w.spawn_placed_piece("stairs", Vector3(f0.x, f0.y, f0.z + 2.4), 0.0)
	w.spawn_placed_piece("chest", Vector3(f0.x - 0.5, deck_y, f0.z - 0.5), 0.0)
	w.spawn_placed_piece("air_pump", Vector3(f0.x + 2.6, w.get_terrain_height(f0.x + 2.6, f0.z - 1.5), f0.z - 1.5), 0.0)
	await _step(4)

	d.chest.add_item("quartz_crystal", 4)
	d.chest.add_item("coral_sample", 3)
	d.unlocked_gear["dive_cutter"] = true
	d.survival.tank_air_seconds = 65.0
	_check(SaveManager.save_state(d.serialize_all()), "Windowed session saves built house & chest to isolated test save")

	main.queue_free()
	await _step(4)

	# Full reload inside 1280x720 window via real continue_saved_game() flow
	var main2 := packed.instantiate() as MainScene
	root.add_child(main2)
	await _step(8)
	var d2 := main2.diver
	var w2 := main2.world
	main2.continue_saved_game()
	d2.autosave_enabled = false
	await _step(4)

	_check(w2.placed_pieces.size() == 7, "Reloaded exact 7 house/station pieces in windowed mode")
	_check(d2.chest.count_item("quartz_crystal") == 4 and d2.chest.count_item("coral_sample") == 3, "Reloaded chest preserves item contents in windowed mode")

	# Use reloaded Air Pump station
	var reloaded_pump: Node3D = null
	for p_node in w2.placed_pieces:
		if p_node is PlacedPiece and (p_node as PlacedPiece).piece_id == "air_pump":
			reloaded_pump = p_node
			break
	_check(reloaded_pump != null, "Located reloaded Air Pump station in world")
	if reloaded_pump != null:
		d2.global_position = reloaded_pump.global_position + Vector3(0.0, 0.2, 1.8)
		var to_rp := (reloaded_pump.global_position + Vector3(0.0, 0.45, 0.0) - d2.head_pivot.global_position).normalized()
		d2.rotation.y = atan2(-to_rp.x, -to_rp.z)
		d2.pitch = atan2(to_rp.y, Vector2(to_rp.x, to_rp.z).length())
		d2.head_pivot.rotation.x = d2.pitch
		await _step(2)
		d2._update_look_ray()
		_check(d2.try_interact_targeted() and is_equal_approx(d2.survival.tank_air_seconds, d2.survival.max_tank_air_seconds), "Reloaded Air Pump refills O2 tank in windowed mode")

	# Walk up reloaded stairs -> block against wall -> walk through doorway
	var stairs_start := Vector3(f0.x, w2.get_terrain_height(f0.x, f0.z + 4.0) + 0.12, f0.z + 4.0)
	_check(await _walk_seam(d2, stairs_start, Vector3(f0.x, deck_y + 0.1, f0.z), false, 80), "Windowed: walks smoothly up reloaded modular stairs")
	_check(await _blocked_by(d2, Vector3(f0.x, deck_y + 0.1, f0.z), Vector3(f0.x, deck_y + 0.1, f0.z - 2.4), true, false, 45), "Windowed: sprint straight blocked by reloaded modular wall")
	_check(await _walk_seam(d2, Vector3(f0.x - 0.3, deck_y + 0.1, f0.z), Vector3(f0.x + 2.2, deck_y + 0.1, f0.z), false, 65), "Windowed: walks through reloaded doorway cleanly")

	# Swim from lagoon onto sea pier ramp (x=16.8 -> 12.15) and walk back to dry shore (-4.8)
	_check(await _walk_seam(d2, Vector3(16.8, -0.35, 0.0), Vector3(-4.8, w2.get_terrain_height(-4.8, 0.0) + 0.2, 0.0), false, 300), "Windowed: swims up pier ramp back onto dry shore")

	# Solid obstacle checks in windowed GPU physics
	var tall_b := Vector3(-5.2, w2.get_terrain_height(-5.2, -7.8) + 0.20, -7.8)
	_check(await _blocked_by(d2, tall_b + Vector3(-2.6, 0.0, 0.0), tall_b + Vector3(1.2, 0.0, 0.0), false, false, 28), "Windowed: TallShoreBoulder blocks walking")
	var arch_pillar := Vector3(30.8, w2.get_terrain_height(31.0, 1.5) + 1.0, -4.2)
	_check(await _blocked_by(d2, arch_pillar + Vector3(-3.0, 0.0, 0.0), arch_pillar + Vector3(1.5, 0.0, 0.0), false, true, 70), "Windowed: ReefArchPillar blocks swimming")

	var wreck := w2.get_node("UnderwaterReefAndWreck/HeroShipwreck") as Node3D
	var hull_solid_side := wreck.to_global(Vector3(-1.0, 1.0, 2.8))
	var hull_start := wreck.to_global(Vector3(-3.5, 1.0, 6.2))
	_check(await _blocked_by(d2, hull_start, hull_solid_side - wreck.global_basis.z * 3.0, true, true, 75), "Windowed: HeroShipwreck hull blocks fast diagonal swim")

	# Locked hatch blocks -> cutter opens -> swim inside hold
	var door_outside := wreck.to_global(Vector3(-0.6, 0.9, -4.5))
	var door_inside := wreck.to_global(Vector3(-0.6, 0.9, -1.0))
	if w2.wreck_hatch != null:
		w2.wreck_hatch.set_cut_open(false)
	await _step(2)
	_check(await _blocked_by(d2, door_outside, door_inside, true, true, 60), "Windowed: Locked shipwreck hatch blocks swim entry")

	d2.select_cutter_tool()
	d2.global_position = door_outside + Vector3(0.0, 0.1, 0.0)
	var to_hatch := (w2.wreck_hatch.global_position - d2.head_pivot.global_position).normalized()
	d2.rotation.y = atan2(-to_hatch.x, -to_hatch.z)
	d2.pitch = atan2(to_hatch.y, Vector2(to_hatch.x, to_hatch.z).length())
	d2.head_pivot.rotation.x = d2.pitch
	await _step(2)
	d2._update_look_ray()
	Input.action_press("interact")
	await _step(140)
	Input.action_release("interact")
	_check(w2.wreck_hatch.is_cut, "Windowed: Dive Cutter opens cargo hatch")
	_check(await _walk_seam(d2, door_outside, door_inside, false, 80), "Windowed: Swims through cut doorway into cargo hold")

	main2.queue_free()
	await process_frame
	SaveManager.cleanup_test_run("windowed_verify")
	print("WINDOWED_VERIFY_SUMMARY: total=%d passed=%d failed=%d skipped=%d" % [_total, _passed, _failures.size(), _skipped])
	if _failures.is_empty():
		print("ALL_WINDOWED_VERIFY_PASSED (%d/%d)" % [_passed, _total])
		quit(0)
	else:
		printerr("WINDOWED_FAILURES: ", _failures)
		quit(1)


func _walk_seam(d: FirstPersonDiver, start_p: Vector3, target_p: Vector3, sprint: bool, frames: int) -> bool:
	d.global_position = start_p
	d.velocity = Vector3.ZERO
	await _step(4)
	var dir := (target_p - start_p).normalized()
	d.rotation.y = atan2(-dir.x, -dir.z)
	d.pitch = clampf(atan2(dir.y, Vector2(dir.x, dir.z).length()), -1.1, 1.1) if d.global_position.y < 0.0 else 0.0
	d.head_pivot.rotation.x = d.pitch
	if sprint:
		Input.action_press("sprint")
	Input.action_press("move_forward")
	for _i in frames:
		if Vector2(target_p.x - d.global_position.x, target_p.z - d.global_position.z).length() < 0.85:
			break
		await physics_frame
	Input.action_release("move_forward")
	if sprint:
		Input.action_release("sprint")
	return Vector2(target_p.x - d.global_position.x, target_p.z - d.global_position.z).length() < 1.25


func _blocked_by(d: FirstPersonDiver, start_p: Vector3, target_p: Vector3, sprint: bool, swim: bool, frames: int) -> bool:
	d.global_position = start_p
	d.velocity = Vector3.ZERO
	await _step(4)
	var dir := (target_p - start_p).normalized()
	d.rotation.y = atan2(-dir.x, -dir.z)
	d.pitch = clampf(atan2(dir.y, Vector2(dir.x, dir.z).length()), -1.2, 1.2) if swim else 0.0
	d.head_pivot.rotation.x = d.pitch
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
	return not passed_through


func _step(n: int) -> void:
	for _i in n:
		await physics_frame
		await process_frame
