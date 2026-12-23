extends SceneTree

var passed := 0
var failed := 0
var main: MainScene
var d: FirstPersonDiver


func _init() -> void:
	call_deferred("_run")


func _check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
	print("[PASS] " if ok else "[FAIL] ", label)


func _run() -> void:
	SaveManager.configure_test_run("audit_regression")
	SaveManager.delete_save()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	main.start_new_game()
	d = main.diver
	d.autosave_enabled = false
	await physics_frame
	await process_frame
	var elapsed := d.survival.simulation_time_seconds
	d._physics_process(0.5)
	_check(d.is_modal_open and d.survival.simulation_time_seconds == elapsed, "Reading the mission board freezes survival")
	var click := InputEventMouseButton.new()
	click.position = root.get_visible_rect().get_center()
	click.pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	root.push_input(click, true)
	click.pressed = false
	root.push_input(click, true)
	_check(not main.hud._quest_board_backdrop.visible and not d.is_modal_open, "Click inside the opening board returns control")
	d.set_physics_process(false)
	await _late_pickups()
	await _storage()
	_rewards()
	_dive()
	await _recovery()
	SaveManager.cleanup_test_run("audit_regression")
	print("AUDIT_SUMMARY: passed=%d failed=%d" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _aim(at: Vector3) -> void:
	var dir := at - d.head_pivot.global_position
	d.rotation.y = atan2(-dir.x, -dir.z)
	d.pitch = atan2(dir.y, Vector2(dir.x, dir.z).length())
	d.head_pivot.rotation.x = d.pitch
	d._update_look_ray()


func _late_pickups() -> void:
	# Approach the cave from its west entrance and the cargo from inside
	# the freighter. Check the aiming ray, including nearby solid objects.
	var offsets := {
		"freighter_cell": Vector3(0.45, 1.3, 1.85),
		"freighter_parts": Vector3(-0.45, 1.3, 1.85),
		"observatory_water": Vector3(-1.35, 1.28, 0.6),
		"cave_left_crystal": Vector3(-1.68, 1.21, 1.24)
	}
	d.unlocked_gear["deep_suit"] = true
	for id: String in offsets:
		var target: PickupItem
		for item in main.world.world_items:
			if item.uid == id:
				target = item
				break
		if target == null:
			_check(false, "Missing pickup " + id)
			continue
		d.global_position = target.global_position + offsets[id] - Vector3.UP * 1.4
		d.sync_dive_state()
		await physics_frame
		_aim(target.global_position)
		_check(d.current_target == target, "Real ray reaches %s (%s)" % [id, d.current_prompt])
	d.unlocked_gear.erase("deep_suit")


func _storage() -> void:
	var starter := d.nearest_chest_piece()
	d.global_position = starter.position + Vector3(0, 0.2, 1.6)
	await physics_frame
	_aim(starter.position + Vector3.UP * 0.32)
	_check(d.current_target == starter, "Real ray hits the starter chest")
	_check(not d.try_dismantle_targeted()["ok"] and d.bag.is_empty_all(), "Reloading cannot farm free chest materials")
	d._autosave_timer = GameConfig.AUTOSAVE_INTERVAL_SECONDS - 0.1
	d._sting_push = Vector3.RIGHT
	d._start_strike("axe")
	d.set_paused(true)
	main.start_new_game()
	_check(d.is_modal_open and not d.is_paused and d._autosave_timer == 0.0 and d.strike_time == 0.0 and d._sting_push.is_zero_approx(), "Restart from Pause clears the old autosave timer and combat state")
	main.hud.dismiss_quest_board()
	d.global_position = d.nearest_chest_piece().position + Vector3(0, 0.2, 1.6)
	d.bag.add_item("stone", 10)
	d.chest.add_item("driftwood", 12)
	d.open_chest_panel()
	var panel := main.hud.craft_panel
	for i in 4:
		await process_frame
	var right := panel._drop_panels[1] as Control
	var scroll := panel._list.get_parent() as ScrollContainer
	_check(right.get_global_rect().end.x <= scroll.get_global_rect().end.x + 1, "Both storage columns fit inside the scroll viewport")
	var too_heavy := {"type": "storage_item", "from_chest": true, "slot_index": 0, "item_id": "driftwood", "qty": 12}
	_check(not panel._drop_storage(too_heavy, false) and d.chest.count_item("driftwood") == 12, "A rejected overweight drag reports failure and preserves stock")
	var stale := {"type": "storage_item", "from_chest": false, "slot_index": 0, "item_id": "coconut", "qty": 1}
	_check(not panel._can_drop_storage(stale, true), "Stale drag cannot transfer the new occupant of a slot")
	_check(not d.bag.remove_at(0, -1) and d.bag.count_item("stone") == 10, "Negative quantities cannot create items")
	_check(not d.transfer_all("bag")["ok"], "An inventory tab cannot act as a storage endpoint")
	_check(d.transfer_storage("chest", true, 0, 1)["ok"] and d.bag.count_item("driftwood") == 1 and d.chest.count_item("driftwood") == 11, "One item can be withdrawn when the full stack is too heavy")
	d.chest.add_item("coconut", 1)
	var partial := d.transfer_all("chest", true)
	_check(partial.get("partial", false) and d.bag.count_item("coconut") == 1 and d.chest.count_item("driftwood") == 11, "Bulk transfer reports skipped stacks")
	panel.close_panel()
	d.bag.from_array([])
	d.chest.from_array([])


func _rewards() -> void:
	var world := main.world
	world.spawn_placed_piece("foundation", Vector3(-14, 1, 6), 0, "audit_floor")
	world.spawn_placed_piece("campfire", Vector3(-13, 1, 6), 0, "audit_fire")
	d.bag.add_item("stone", 16)
	d.bag.add_item("plant_fiber", 1)
	d.chest.add_item("stone", GameConfig.CHEST_SLOT_COUNT * 10)
	d._check_quest_rewards()
	_check(not d.quest.claimed_rewards.get("build_camp", false) and d.bag.count_item("clean_water") == 0, "Insufficient space defers the whole reward")
	_check(SaveManager.save_state(d.serialize_all()), "Pending reward can be saved")
	d.deserialize_all(SaveManager.load_state())
	d.bag.remove_item("stone", 3)
	d._check_quest_rewards()
	d._check_quest_rewards()
	_check(d.bag.count_item("clean_water") == 1 and d.bag.count_item("coconut") == 1, "Reward arrives exactly once after reload and freeing space")
	d.bag.from_array([])
	d.chest.from_array([])
	d.quest.signal_repaired = true
	main._on_save_requested(true)
	var saved := SaveManager.load_state()
	_check(saved["quest_rewards"].get("repair_tower", false) and d.bag.count_item("coconut") == 2, "Victory autosave includes the final reward before the next physics tick")
	d.deserialize_all(saved)
	d._check_quest_rewards()
	_check(d.bag.count_item("coconut") == 2, "Reloading victory never pays twice")
	var broken := saved.duplicate(true)
	broken["quest_rewards"] = ["build_camp"]
	_check(not SaveManager.save_state(broken), "Malformed reward data cannot replace a valid save")
	var old := saved.duplicate(true)
	old.erase("quest_rewards")
	d.deserialize_all(old)
	d._check_quest_rewards()
	_check(d.bag.count_item("coconut") == 2, "Pre-reward saves skip retroactive payouts")


func _dive() -> void:
	d.unlocked_gear = {"dive_cutter": true, "dive_knife": true, "deep_suit": true}
	d.select_cutter_tool()
	d.toggle_torch()
	var light_save := d.serialize_all()
	d.select_empty_hand()
	d.deserialize_all(light_save)
	_check(d.equipped_slot == 4 and d.torch_lit and d.dive_light.visible, "Reload restores the cutter shoulder light")
	d.equip_torch(true)
	d.select_harvest_tool(9)
	light_save = d.serialize_all()
	d.select_empty_hand()
	d.deserialize_all(light_save)
	_check(d.equipped_slot == 9 and d.torch_lit and d.dive_light.visible, "Reload restores the knife shoulder light")
	var vent := main.world.expedition.cave_vent
	d.global_position = vent - Vector3.UP * 1.4
	d.sync_dive_state()
	d.survival.tank_air_seconds = 9.0
	_check(_oxygen_distance() < 1.0, "In the cave the compass points to the emergency vent")
	d.unlocked_gear.erase("deep_suit")
	_check(_oxygen_distance() > 1.0, "Without a suit the compass avoids the pressure-locked cave")
	for i in 12:
		main.world.expedition.deploy_buoy(vent + Vector3.RIGHT * i)
	main.hud.apply_state(d.get_hud_state())
	_check("Bọt khí O2" in main.hud._waypoint_label.text and main.hud._waypoint_label.get_minimum_size().x <= 460, "Many buoys cannot push oxygen guidance outside the compass")


func _oxygen_distance() -> float:
	for marker in d._get_waypoints():
		if marker["name"] == "Bọt khí O2":
			return marker["offset"].length()
	return INF


func _recovery() -> void:
	d.bag.from_array([])
	d.bag.add_item("signal_core", 1)
	d.bag.add_item("stone", 2)
	d._respawn_at_beach()
	var exp := main.world.expedition
	_check(exp.caches.size() == 2 and exp.caches[0].position.distance_to(exp.caches[1].position) > 0.8, "Offshore loot and signal core have separate hit boxes")
	var legacy := d.serialize_all()
	legacy["expedition"]["caches"][1]["at"] = legacy["expedition"]["caches"][0]["at"].duplicate()
	d.deserialize_all(legacy)
	await physics_frame
	_check(exp.caches[0].position.distance_to(exp.caches[1].position) > 0.8, "Legacy overlapping caches separate on load")
	var cache := d._pending_core_cache()
	d.global_position = cache.position + Vector3(0, -1.2, 1.5)
	await physics_frame
	_aim(cache.position)
	_check(d.current_target == cache and d.try_interact_targeted(), "Can target the priority cache using the real ray")
	var panel := main.hud.craft_panel
	_check(panel.visible and panel._active_tab == "recovery", "E opens recovery directly")
	var drag := {"type": "storage_item", "from_chest": false, "slot_index": 0, "item_id": "stone", "qty": 1}
	d.bag.add_item("stone", 1)
	_check(not panel._can_drop_storage(drag, true), "Recovery UI never offers deposits")
	_check(d.transfer_all("recovery", true)["ok"] and d.bag.count_item("signal_core") == 1, "Take all recovers the core")
	panel.close_panel()
	await process_frame
	_check(exp.caches.size() == 1 and not is_instance_valid(cache), "Empty cache stops blocking the other bag")
	_check(not d.transfer_all("recovery", true)["ok"], "A closed empty cache cannot be used again")
	_aim(exp.caches[0].position)
	_check(d.try_interact_targeted() and d.transfer_all("recovery", true)["ok"] and d.bag.count_item("stone") == 3, "Second cache is reachable without a reload")
	panel.close_panel()
