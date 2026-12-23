extends SceneTree

## From the beach to the arch using movement, collisions, look rays and input.
## No teleports, inventory injection, or substituted world fixtures.
var passed := 0
var failed := 0
var d: FirstPersonDiver
var game: MainScene


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	SaveManager.configure_test_run("walkthrough")
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.start_new_game()
	d = game.diver
	d.autosave_enabled = false
	_press(KEY_ENTER)
	await _step(12)
	_check(not d.is_modal_open and not game.hud._quest_board_backdrop.visible, "Enter dismisses the mission board")
	var invisible: Array[String] = []
	for item in game.world.world_items:
		if item.interact_kind != "item":
			continue
		var rendered := false
		for child in item.get_children():
			if child is MeshInstance3D and child.mesh != null and child.visible:
				rendered = true
		if not rendered:
			invisible.append(item.uid)
	_check(invisible.is_empty(), "All pickups have visible geometry, missing %s" % str(invisible))
	for id in ["starter_wood", "starter_stone", "starter_fiber"]:
		await _pickup(id)
	var at := Vector3(-9.6, game.world.get_terrain_height(-9.6, 4.8), 4.8)
	_aim(at)
	_press(KEY_B)
	await _step(2)
	_check(d.build_preview_valid, "Can build a foundation with the beach pickups")
	var left := InputEventMouseButton.new()
	left.button_index = MOUSE_BUTTON_LEFT
	left.pressed = true
	left.position = root.get_visible_rect().get_center()
	root.push_input(left, true)
	left.pressed = false
	root.push_input(left, true)
	_press(KEY_B)
	_check(d.has_station("foundation") and d.bag.count_item("driftwood") == 0 and d.bag.count_item("stone") == 0, "Click places the first foundation and pays its cost")
	await _walk(Vector2(-8.2, 0), 0.45)
	await _walk(Vector2(13, 0), 0.6)
	await _walk(Vector2(20, -3.2), 1.9)
	for id in ["mod_rescue", "cu_rescue_1", "rb_rescue", "cu_rescue_2", "qz_arch_1", "qz_arch_2"]:
		await _pickup(id, true)
	var air := d.survival.tank_air_seconds
	_check(d.is_submerged and air < GameConfig.TANK_AIR_BASE_SECONDS, "Diving consumes air")
	Input.action_press("jump_or_up")
	await _step(115)
	Input.action_release("jump_or_up")
	_check(not d.is_submerged and d.survival.tank_air_seconds <= air, "Can surface without refilling the tank")
	_check(d.bag.count_item("cutter_module") == 1 and d.bag.count_item("copper_scrap") == 6 and d.bag.count_item("rubber") == 3 and d.bag.count_item("quartz_crystal") == 4, "All four rescue drops and both quartz clusters fit in the starting bag")
	_press(KEY_F5)
	var saved := SaveManager.load_state()
	_check("mod_rescue" in saved.get("collected_uids", []), "F5 persists the real module pickup")
	d.deserialize_all(saved)
	for item in game.world.world_items:
		if item.uid == "mod_rescue":
			_check(not item.is_available() and d.bag.count_item("cutter_module") == 1, "Reload does not duplicate the cutter module")
	print("FIRST_DIVE_SUMMARY: passed=%d failed=%d depth=%.2f tank=%.2f elapsed=%.2f" % [passed, failed, d.survival.max_depth_meters, d.survival.tank_air_seconds, d.survival.simulation_time_seconds])
	SaveManager.cleanup_test_run("walkthrough")
	quit(0 if failed == 0 else 1)


func _check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
	print("[PASS] " if ok else "[FAIL] ", label)


func _step(n: int) -> void:
	for i in n:
		await physics_frame


func _press(k: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = k
	event.pressed = true
	root.push_input(event, true)
	event.pressed = false
	root.push_input(event, true)


func _aim(at: Vector3) -> void:
	var dir := at - d.head_pivot.global_position
	d.rotation.y = atan2(-dir.x, -dir.z)
	d.pitch = atan2(dir.y, Vector2(dir.x, dir.z).length())
	d.head_pivot.rotation.x = d.pitch
	d._update_look_ray()


func _walk(dest: Vector2, stop: float) -> void:
	Input.action_press("move_forward")
	for i in 350:
		var dir := dest - Vector2(d.position.x, d.position.z)
		if dir.length() < stop:
			break
		_aim(Vector3(dest.x, d.head_pivot.global_position.y, dest.y))
		await physics_frame
	Input.action_release("move_forward")
	await _step(12)


func _pickup(id: String, swim: bool = false) -> void:
	var item: PickupItem
	for p in game.world.world_items:
		if p.uid == id:
			item = p
			break
	if item == null:
		_check(false, "Missing pickup " + id)
		return
	if swim:
		Input.action_press("move_forward")
		for i in 150:
			if d.head_pivot.global_position.distance_to(item.position) < 1.85:
				break
			_aim(item.position + Vector3.UP * 0.85)
			await physics_frame
		Input.action_release("move_forward")
		await _step(8)
	else:
		await _walk(Vector2(item.position.x, item.position.z), 1.15)
	_aim(item.position)
	var targeted := d.current_target == item
	var before := d.bag.count_item(item.item_id)
	_press(KEY_E)
	_check(targeted and d.bag.count_item(item.item_id) == before + item.qty, "Collect %s with E at %s" % [id, d.position])
