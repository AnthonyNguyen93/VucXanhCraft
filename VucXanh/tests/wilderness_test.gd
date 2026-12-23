extends SceneTree

var _passes := 0
var _failures := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	SaveManager.configure_test_run("wilderness")
	SaveManager.delete_save()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as MainScene
	root.add_child(main)
	main.start_new_game()
	main.hud.dismiss_quest_board()
	main.diver.autosave_enabled = false
	main.diver.set_physics_process(false)
	await physics_frame
	_check_build_camera(main.diver)
	await _check_pickup_distance(main)
	_check_territories(main.world)
	await _check_hunting(main)
	var old := main.diver.serialize_all()
	old["expedition"].erase("wildlife")
	_check(SaveManager.save_state(old), "V2 save without wildlife data remains readable")
	main.diver.deserialize_all(SaveManager.load_state())
	_check(not (main.world.expedition.wildlife["boar_home_0"] as WildlifeAnimal).harvested, "Older saves populate wildlife normally")
	SaveManager.cleanup_test_run("wilderness")
	print("WILDERNESS_SUMMARY: passed=%d failed=%d" % [_passes, _failures])
	quit(0 if _failures == 0 else 1)


func _check_build_camera(diver: FirstPersonDiver) -> void:
	root.push_input(_key(KEY_B), true)
	_check(diver.build_mode_active and not diver._uses_cursor(), "B keeps normal mouse look by default")
	root.push_input(_key(KEY_T), true)
	_check(diver.build_cursor_visible and diver._uses_cursor(), "T releases the cursor for the building palette")
	var right := InputEventMouseButton.new()
	right.button_index = MOUSE_BUTTON_RIGHT
	right.pressed = true
	root.push_input(right, true)
	var yaw := diver.rotation.y
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(60, -16)
	root.push_input(motion, true)
	_check(not is_equal_approx(yaw, diver.rotation.y), "Right drag rotates the view even with palette cursor active")
	right = InputEventMouseButton.new()
	right.button_index = MOUSE_BUTTON_RIGHT
	root.push_input(right, true)
	_check(diver.build_mode_active and not diver._look_drag, "Releasing right drag does not close the blueprint")
	root.push_input(_key(KEY_ESCAPE), true)
	_check(not diver.build_mode_active and not diver._uses_cursor(), "Esc exits build mode and restores normal camera mode")
	root.push_input(_key(KEY_ESCAPE), true)
	_check(diver.is_paused and diver._uses_cursor(), "Esc opens pause and releases mouse for menus")
	root.push_input(_key(KEY_ESCAPE), true)
	_check(not diver.is_paused and not diver._uses_cursor(), "Esc resumes and restores the gameplay mouse mode")


func _check_pickup_distance(main: MainScene) -> void:
	var diver := main.diver
	var item: PickupItem
	for pickup in main.world.world_items:
		if pickup.uid == "starter_wood":
			item = pickup
	var at := item.global_position
	_aim(diver, at + Vector3(0, -1.05, 3.25), at)
	await physics_frame
	_check(not diver.try_interact_targeted() and "Lại gần" in diver.current_prompt and diver.bag.count_item("driftwood") == 0,
		"An item visible at three metres cannot be picked up")
	_aim(diver, at + Vector3(0, -1.05, 1.36), at)
	await physics_frame
	_check(diver.try_interact_targeted() and diver.bag.count_item("driftwood") == 3, "Walking closer allows the same pickup")


func _check_territories(world: IslandReefWorld) -> void:
	var exp := world.expedition
	var populated := {}
	var compatible := true
	for animal: WildlifeAnimal in exp.wildlife.values():
		populated[animal.species] = int(populated.get(animal.species, 0)) + 1
		if animal.on_land():
			compatible = compatible and animal.position.y > 0.0
		else:
			var depth := -animal.position.y
			compatible = compatible and depth >= float(animal.spec["min_depth"]) - 0.001 and depth <= float(animal.spec["max_depth"]) + 0.001
	_check(populated.size() == 5 and compatible, "All five new species spawn in the correct terrestrial or depth habitat")
	_check(world.fish.size() >= 50, "Separate schools populate the bays, reef and outer islands")
	var home: Vector2 = ExpeditionWorld.SITES["home"]
	_check(GameConfig.WORLD_EDGE * 2.0 >= 1000.0 and home.distance_to(GameConfig.NORTHEAST_ISLAND) > 400.0
		and home.distance_to(GameConfig.SOUTH_ISLAND) > 400.0, "Exploration extent and sailing legs are substantially larger")
	_check(exp.deposits["home_wood_0"].position.distance_to(exp.deposits["home_wood_7"].position) > 25.0, "Wood nodes follow forest and driftwood clusters")
	_check(exp.deposits["home_palm_0"].get_child(0).get_child_count() >= 7, "Harvestable palms use a frond cluster instead of the log model")


func _check_hunting(main: MainScene) -> void:
	var d := main.diver
	var w := main.world
	var boar := w.expedition.wildlife["boar_home_0"] as WildlifeAnimal
	d.unlocked_gear["fish_spear"] = true
	d.select_harvest_tool(8)
	_aim(d, boar.position + Vector3(0, 0.10, 2.55), boar.position + Vector3.UP * 0.50)
	await physics_frame
	_check(not d.try_interact_targeted(), "Living animals cannot be looted")
	_check(d._try_hunt_targeted() and boar.health == 2, "Aimed hunt reduces animal health")
	d._catch_cooldown = 0.0
	_check(d._try_hunt_targeted() and boar.health == 0, "A second hit defeats the boar")
	_aim(d, boar.position + Vector3(0, 0, 1.63), boar.position + Vector3.UP * 0.36)
	await physics_frame
	_check(d.try_interact_targeted() and d.bag.count_item("raw_boar") == 3, "Defeated animal can be harvested up close")
	_check(not d.try_interact_targeted() and d.bag.count_item("raw_boar") == 3, "Harvesting the same carcass cannot duplicate meat")
	_check(SaveManager.save_state(d.serialize_all()), "Wildlife state saves with the inventory")
	d.deserialize_all(SaveManager.load_state())
	_check(boar.harvested and d.bag.count_item("raw_boar") == 3, "Reload preserves the harvested carcass and meat")
	var camp := Vector3(-20, w.get_terrain_height(-20, 11), 11)
	w.spawn_placed_piece("campfire", camp, 0)
	d.global_position = camp + Vector3(0, 0.2, 2.0)
	_check(d.craft_recipe("roast_boar")["ok"] and d.bag.count_item("roasted_boar") == 1 and d.bag.count_item("raw_boar") == 2,
		"Campfire converts raw animal meat into edible food")
	d.survival.hunger = 30.0
	_check(d.consume_quick_food()["ok"] and is_equal_approx(d.survival.hunger, 76.0), "Roasted meat restores hunger")
	var shark := w.expedition.wildlife["shark_channel_0"] as WildlifeAnimal
	d._catch_cooldown = 0.0
	d.select_harvest_tool(8)
	d.is_submerged = true
	_aim(d, shark.position + Vector3(0, -1.40, 2.35), shark.position)
	await physics_frame
	_check(d._try_hunt_targeted() and shark.health == 8, "Shark remains unharmed without the reinforced spear")
	d.unlocked_gear["reef_spear"] = true
	d._catch_cooldown = 0.0
	_check(d._try_hunt_targeted() and shark.health == 5, "Reinforced spear can hunt the higher-tier animal")
	_check(main.hud._stone_tool_poses.has("icon_axe") and main.hud._stone_tool_poses.has("icon_pick"),
		"Axe and pick have illustrated held-tool poses")


func _aim(diver: FirstPersonDiver, feet: Vector3, target: Vector3) -> void:
	diver.global_position = feet
	var dir := target - diver.head_pivot.global_position
	diver.rotation.y = atan2(-dir.x, -dir.z)
	diver.pitch = atan2(dir.y, Vector2(dir.x, dir.z).length())
	diver.head_pivot.rotation.x = diver.pitch


func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	return event


func _check(ok: bool, message: String) -> void:
	if ok:
		_passes += 1
		print("[PASS] ", message)
	else:
		_failures += 1
		printerr("[FAIL] ", message)
