extends SceneTree

var _passed := 0
var _failures: Array[String] = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	SaveManager.configure_test_run("balance_regression")
	SaveManager.delete_save()
	_check_survival_math()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as MainScene
	root.add_child(main)
	main.start_new_game()
	main.hud.dismiss_quest_board()
	main.diver.autosave_enabled = false
	main.diver.set_physics_process(false)
	await physics_frame
	await _check_coastal_hold(main)
	await _check_base(main)
	await _check_recovery_and_load(main)
	await _check_predator(main)
	SaveManager.cleanup_test_run("balance_regression")
	print("BALANCE_REGRESSION_SUMMARY: passed=%d failed=%d" % [_passed, _failures.size()])
	quit(0 if _failures.is_empty() else 1)


func _check_survival_math() -> void:
	var vitals := SurvivalModel.new()
	vitals.step_stamina(1.0, true, false)
	_check(vitals.stamina == 100.0, "Shift without motion costs no stamina")
	vitals.step_stamina(1.0, true, true)
	_check(vitals.stamina == 82.0, "Sprinting spends 18 stamina per second")
	vitals.step_stamina(5.0, true, true)
	_check(not vitals.can_sprint() and vitals.stamina == 0.0, "Empty stamina locks sprint")
	vitals.step_stamina(0.5, true, false)
	_check(vitals.stamina == 0.0, "Letting go of Shift is required to recover")
	vitals.step_stamina(0.8, false, false)
	_check(is_equal_approx(vitals.stamina, 23.92) and not vitals.can_sprint(), "Well-fed recovery is 15% faster and lock remains below 25")
	vitals.step_stamina(0.1, false, false)
	_check(vitals.can_sprint(), "Sprint unlocks when stamina reaches 25")
	vitals.stamina_buff_seconds = 2.0
	var stamina_before := vitals.stamina
	vitals.step_stamina(1.0, true, true)
	_check(is_equal_approx(stamina_before - vitals.stamina, 15.3) and vitals.stamina_buff_seconds == 1.0, "Smoked fish reduces stamina drain by 15%")
	vitals.health = 51.0
	vitals.step(1.0, false, 0.0, 0)
	_check(is_equal_approx(vitals.health, 52.5) and is_equal_approx(vitals.hunger, 87.968) and is_equal_approx(vitals.thirst, 83.952),
		"Well-fed land healing and revised hunger/thirst rates match their targets")
	vitals.thirst = 69.0
	vitals.step(1.0, false, 0.0, 0)
	_check(is_equal_approx(vitals.health, 52.5), "Thirst below 70 disables the well-fed bonus")


func _check_coastal_hold(main: MainScene) -> void:
	var d := main.diver
	var w := main.world
	var exp := w.expedition
	var coastal := w.wreck_hatch
	var chart := exp.get_node(ExpeditionWorld.COASTAL_CHART) as ExpeditionMarker
	var supplies := exp.get_node(ExpeditionWorld.COASTAL_SUPPLIES) as ExpeditionMarker
	_check(chart.visible and supplies.visible and chart.global_position.distance_to(coastal.global_position) < 4.0,
		"New campaigns spawn the chart and supplies in the coastal cargo hold")
	_check(not d._interact_expedition(chart) and not d._interact_expedition(supplies), "Locked hold never grants chart or supplies")
	d.unlocked_gear["dive_cutter"] = true
	d.select_cutter_tool()
	_aim(d, coastal.to_global(Vector3(0.0, -1.15, -1.9)), coastal.global_position)
	await physics_frame
	d._update_look_ray()
	_check(d.current_target == coastal and d.get_hud_state()["objective_target_name"] == "Tàu đắm ven bờ",
		"Coastal hatch is targetable and its HUD destination is named correctly")
	_check(not d.try_interact_targeted() and not coastal.is_cut, "A tap cannot cut the hatch open")
	d._step_cutting(1.0, true)
	_check(is_equal_approx(coastal.cut_progress, 1.0) and not coastal.is_cut, "Holding starts partial cut progress")
	d._step_cutting(0.5, false)
	_check(is_equal_approx(coastal.cut_progress, 0.55), "Releasing the cutter makes progress decay")
	d._step_cutting(1.66, true)
	_check(coastal.is_cut and d.quest.wreck_hatch_cut, "Holding until 2.2 seconds opens the coastal hatch")
	_aim(d, w._wreck.to_global(Vector3(-0.52, 0.09, -1.32)), chart.global_position)
	await physics_frame
	_check(d.try_interact_targeted() and exp.charts.has(ExpeditionWorld.COASTAL_CHART), "Chart is readable through the actual interaction ray")
	_aim(d, w._wreck.to_global(Vector3(-0.62, 0.14, -1.48)), supplies.global_position)
	await physics_frame
	var capacity := d.bag.max_weight_kg
	d.bag.max_weight_kg = 3.0
	_check(not d.try_interact_targeted() and d.bag.count_item("iron_scrap") == 0 and not d.collected_pickup_uids.has(ExpeditionWorld.COASTAL_SUPPLIES),
		"A crate that will not fit leaves the bag and loot flag unchanged")
	d.bag.max_weight_kg = capacity
	_check(d.try_interact_targeted() and d.bag.count_item("iron_scrap") == 3 and d.bag.count_item("rubber") == 2 and d.bag.count_item("battery") == 1,
		"Coastal crate grants all supplies together")
	_check(not d.try_interact_targeted() and d.bag.count_item("iron_scrap") == 3, "Coastal crate cannot be looted twice")
	_check(d.get_hud_state()["objective_target_name"] == "Cầu tàu", "Clearing the hold advances the objective to launching the raft")
	root.push_input(_key(KEY_J, true), true)
	root.push_input(_key(KEY_J, false), true)
	await process_frame
	_check(main.hud.craft_panel.visible and main.hud.craft_panel._active_tab == "journal", "J opens the expedition journal")
	main.hud.craft_panel.close_panel()
	d.bag = InventoryContainer.new(GameConfig.BAG_SLOT_COUNT, GameConfig.MAX_BAG_WEIGHT_KG_BASE, false)


func _check_base(main: MainScene) -> void:
	var d := main.diver
	var w := main.world
	var camp := Vector3(-20.0, w.get_terrain_height(-20.0, 9.0), 9.0)
	w.spawn_placed_piece("campfire", camp + Vector3(2, 0, 0), 0)
	w.spawn_placed_piece("research", camp + Vector3(-2, 0, 0), 0)
	d.global_position = camp + Vector3(0, 0, 1.7)
	var resources := {"coral_sample": 4, "resin": 3, "raw_fish": 2, "hardwood": 1}
	for item: String in resources:
		d.bag.add_item(item, resources[item])
	_check(d.craft_recipe("coral_salve", "campfire")["ok"] and d.craft_recipe("coral_salve", "research")["ok"], "Both stations can craft coral salve")
	d.is_submerged = true
	d.survival.health = 42.0
	_check(d.consume_quick_heal()["ok"] and is_equal_approx(d.survival.health, 87.0), "Quick coral salve restores 45 health underwater")
	d.is_submerged = false
	_check(d.craft_recipe("smoked_fish")["ok"], "Campfire crafts smoked fish from two fish, hardwood and resin")
	d.survival.hunger = 20.0
	_check(d.consume_quick_food()["ok"] and d.survival.hunger == 75.0 and d.survival.stamina_buff_seconds == 180.0, "Eating smoked fish grants its full duration buff")
	_check(GameConfig.BUILD_PIECES["beacon_lantern"]["cost"] == {"driftwood": 2, "flint": 2, "resin": 1, "quartz_crystal": 1}
		and GameConfig.BUILD_PIECES["hammock"]["cost"] == {"driftwood": 3, "plant_fiber": 4}, "Both new structures specify their material costs")
	var lantern := w.spawn_placed_piece("beacon_lantern", camp + Vector3(2.8, 0, 2.0), 0)
	lantern.update_beacon(0.0)
	var light := lantern.get_node("LanternLight") as OmniLight3D
	var lit := light.light_energy > 1.0
	lantern.update_beacon(1.0)
	_check(lit and light.light_energy == 0.0, "Beacon lantern lights at night and turns off in daylight")
	var hammock := w.spawn_placed_piece("hammock", camp, 0)
	d.global_position = hammock.global_position + Vector3(0, 0, 1.7)
	d.survival.health = 31.0
	w.expedition.clock = 670.0
	_check(d.try_sleep() and d.custom_respawn_uid == hammock.uid and d.survival.health == 71.0, "Sleeping by the hammock restores 40 health and sets respawn")
	var remote := Vector3(112.0, w.get_terrain_height(112.0, -63.0), -63.0)
	var result := w.validate_build_placement("chest", remote, 0, remote + Vector3(0, 0, 3))
	_check(not result["ok"] and "Khoang bè" in result["reason"], "Island chest placement explains the raft cargo alternative")
	w.spawn_placed_piece("chest", remote, 0, "legacy-remote-chest")
	d.global_position = remote + Vector3(0, 0, 2.3)
	_check(not d.near_station("chest"), "An old remote chest cannot expose home inventory")


func _check_recovery_and_load(main: MainScene) -> void:
	var d := main.diver
	var w := main.world
	var exp := w.expedition
	exp.set_raft(true)
	d.unlocked_gear["sail_raft"] = true
	exp.cargo.add_item("rubber", 5)
	w._dock_raft.position = Vector3(90.0, ExpeditionWorld.DOCK.y, 30.0)
	var post := exp.get_node("pier_mooring_post") as ExpeditionMarker
	_aim(d, post.position + Vector3(-2.3, -0.4, 0), post.position)
	await physics_frame
	_check(d.try_interact_targeted() and w._dock_raft.position.is_equal_approx(ExpeditionWorld.DOCK) and exp.cargo.count_item("rubber") == 5,
		"Interacting with the mooring post recalls raft and preserves cargo")
	exp.leave_raft(d)
	_check(d.global_position.y > 0.6 and d.global_position.distance_to(w._dock_raft.position) < 2.0, "Leaving the helm places the diver on deck")
	d.bag.add_item("signal_core", 1)
	d.survival.tank_air_seconds = 0.0
	d.global_position = Vector3(181, -52, 49)
	d._respawn_at_beach()
	var cache := d._pending_core_cache()
	_check(d.bag.count_item("signal_core") == 0 and cache != null and cache.position.y > 0.30,
		"Offshore death leaves a persistent priority core pickup above water")
	_check(d.survival.tank_air_seconds == 60.0 and d.global_position.distance_to(w.get_spawn_transform().origin) > 2.0,
		"First death restores 60 seconds of tank air and uses the selected hammock")
	var v2 := d.serialize_all()
	v2["pos"] = [97.0, -16.0, 27.0]
	_check(SaveManager.save_state(v2), "New stamina, priority recovery, and hammock fields fit the v2 save schema")
	main.continue_saved_game()
	var air := d.survival.get_total_o2_seconds()
	d._physics_process(2.0)
	_check(d.is_submerged and d.is_paused and air == d.survival.get_total_o2_seconds() and "O2" in main.hud._pause_context.text,
		"Continuing underwater pauses with depth and oxygen before simulation advances")
	var seconds := air / SurvivalModel.air_use_per_second_at_depth(d.survival.depth_meters)
	_check(("%.0f giây bơi thường" % seconds) in main.hud._pause_context.text, "Resume estimates air at saved depth")
	_check(d._pending_core_cache() != null and d.custom_respawn_uid == v2["custom_respawn_uid"], "Priority marker and selected hammock survive restore")
	var offshore := v2.duplicate(true)
	offshore["pos"] = [99.0, 0.75, 30.0]
	offshore["expedition"]["piloting"] = true
	offshore["expedition"]["raft_position"] = [99.0, 0.22, 30.0]
	_check(SaveManager.save_state(offshore), "Offshore raft checkpoint can be saved")
	main.continue_saved_game()
	_check(d.is_paused and not d.is_submerged and exp.piloting and "bè ngoài khơi" in main.hud._pause_context.text,
		"Continuing on the raft offshore also pauses")
	var old := v2.duplicate(true)
	old.erase("custom_respawn_uid")
	old.erase("expedition")
	old.erase("expedition_enabled")
	old["survival"].erase("stamina")
	old["survival"].erase("sprint_exhausted")
	old["survival"].erase("stamina_buff_seconds")
	_check(SaveManager.save_state(old), "Older v2 save without new fields is accepted")
	d.deserialize_all(SaveManager.load_state())
	_check(w.legacy_route and d.custom_respawn_uid.is_empty() and d.survival.stamina == 100.0 and d.survival.stamina_buff_seconds == 0.0,
		"Old save keeps the legacy route and safe stamina defaults")
	d.set_paused(false)


func _check_predator(main: MainScene) -> void:
	var d := main.diver
	var exp := main.world.expedition
	d.is_submerged = true
	d.torch_lit = true
	d.unlocked_gear["trim_ballast"] = true
	d.global_position = Vector3(72.0, -5.0, -25.0)
	d.survival.stamina = 100.0
	d.survival.tank_air_seconds = 100.0
	d.sync_dive_state()
	Input.action_press("sprint")
	Input.action_press("move_forward")
	d._physics_process(0.08)
	Input.action_release("move_forward")
	Input.action_release("sprint")
	_check(d.fast_active and d.survival.stamina < 100.0 and d.survival.tank_air_seconds < 100.0, "Actual sprint input while swimming drains stamina and air")
	_check(is_equal_approx(d._air_multiplier(), 1.3 * 0.85), "Swim sprint and trim ballast multiply their oxygen factors")
	var quiet := SurvivalModel.new()
	var fast := SurvivalModel.new()
	quiet.step(1, true, 13, 0, 0.85)
	fast.step(1, true, 13, 0, d._air_multiplier())
	_check(is_equal_approx((120.0 - fast.tank_air_seconds) / (120.0 - quiet.tank_air_seconds), 1.3), "A second of fast swimming uses 1.3× the oxygen")
	var eye := exp._predator_home + Vector3(0.0, 0.0, 2.0)
	d.global_position = eye - Vector3.UP * 1.4
	d.rotation.y = 0.0
	d.head_pivot.rotation.x = 0.0
	await physics_frame
	exp._update_predator(0.1, d, eye)
	_check(exp._predator_state == ExpeditionWorld.PredatorState.WARN and exp._warn_left > 0.95, "The predator warns for 1.1 seconds before the chase")
	exp._update_predator(1.05, d, eye)
	_check(exp._predator_state == ExpeditionWorld.PredatorState.CHASE, "Warning advances to chase after its timer")
	d.bag.add_item("raw_fish", 1)
	_check(d.try_drop_bait() and d.bag.count_item("raw_fish") == 0 and exp._bait_left == 10.0, "Bait consumes one fish and lasts ten seconds")
	exp._update_predator(0.3, d, eye)
	_check(exp._predator_state == ExpeditionWorld.PredatorState.RETREAT, "Predator diverts toward a reachable bait")
	exp.step(0.05, d)
	_check(main.world.fish.size() >= 22 and exp.cave_vent.y < -42.0, "Both outer fish schools and an emergency cave vent exist")


func _aim(d: FirstPersonDiver, feet: Vector3, target: Vector3) -> void:
	d.global_position = feet
	var direction := target - d.head_pivot.global_position
	d.rotation.y = atan2(-direction.x, -direction.z)
	d.pitch = atan2(direction.y, Vector2(direction.x, direction.z).length())
	d.head_pivot.rotation.x = d.pitch


func _key(code: Key, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	return event


func _check(condition: bool, message: String) -> void:
	if condition:
		_passed += 1
		print("[PASS] ", message)
	else:
		_failures.append(message)
		printerr("[FAIL] ", message)
