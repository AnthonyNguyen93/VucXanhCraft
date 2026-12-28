extends SceneTree

var _passed := 0
var _failed := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	SaveManager.configure_test_run("expedition_suite")
	SaveManager.delete_save()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as MainScene
	root.add_child(main)
	main.start_new_game()
	main.hud.dismiss_quest_board()
	var world := main.world
	var diver := main.diver
	var exp := world.expedition
	diver.autosave_enabled = false
	await physics_frame
	_check(not world.legacy_route and exp.explored.size() == 9, "Fresh campaign starts with a locally revealed chart")
	for center: Vector2 in [GameConfig.NORTHEAST_ISLAND, GameConfig.SOUTH_ISLAND]:
		_check(world.get_terrain_height(center.x, center.y) > 8.0, "Expanded island has walkable upland")
	_check(world.get_terrain_height(112.0, -63.0) > 3.0 and world.get_terrain_height(21.0, 145.0) > 3.0,
		"Older checkpoints still have dry land on the original islands")
	_check(world.get_terrain_height(95.0, 26.0) < -17.0 and world.get_terrain_height(131.0, 23.0) < -31.0 and world.get_terrain_height(176.0, 48.0) < -50.0, "Reef, freighter, and cave reach different depth tiers")

	diver.set_physics_process(false)
	diver.bag.add_item("driftwood", 2)
	diver.bag.add_item("stone", 2)
	_check(diver.craft_recipe("craft_stone_axe")["ok"] and diver.craft_recipe("craft_stone_pick")["ok"], "Stone tools take only loose starter wood and stone in the bag")
	diver.select_harvest_tool(6)
	var palm := exp.deposits["home_palm_0"] as HarvestNode
	_aim(diver, palm.position + Vector3(0, 0, 2.0), palm.position + Vector3.UP * 0.38)
	await physics_frame
	_check(diver.try_harvest() and palm.health == 1, "Aimed axe strike reduces a palm node's HP")
	diver._catch_cooldown = 0.0
	_check(diver.try_harvest() and diver.bag.count_item("plant_fiber") == 4 and palm.health == 0, "Final axe strike grants fibre once")
	diver.select_harvest_tool(7)
	var rock := exp.deposits["home_rock_0"] as HarvestNode
	_aim(diver, rock.position + Vector3(0, 0, -2.0), rock.position + Vector3.UP * 0.42)
	await physics_frame
	for i in 3:
		diver._catch_cooldown = 0.0
		diver.try_harvest()
	_check(rock.health == 0 and diver.bag.count_item("flint") == 2, "Aimed pick strikes break rock and grant flint")
	var titan := exp.deposits["deep_titan_0"] as HarvestNode
	_check(diver._harvest_power(titan) == 0, "Stone pick is rejected on titanium")

	var camp := Vector3(-20.0, world.get_terrain_height(-20, 4), 4.0)
	world.spawn_placed_piece("chest", camp, 0)
	world.spawn_placed_piece("workbench", camp + Vector3(2, 0, 0), 0)
	world.spawn_placed_piece("research", camp + Vector3(-2, 0, 0), 0)
	diver.global_position = camp + Vector3(0, 0, 2)
	diver.bag.split_slot(0)
	var fiber_total := diver.bag.count_item("plant_fiber")
	_check(diver.transfer_storage("chest", false, 0, 1)["ok"] and diver.quick_transfer("chest")["ok"] and diver.chest.count_item("plant_fiber") == fiber_total, "One-item and quick deposit preserve the full split stack")
	diver.global_position = Vector3(30, 0, 4)
	_check(not diver.transfer_storage("chest", true, 0, 1)["ok"] and not diver.craft_recipe("craft_raft")["ok"], "Far-away chest and workbench cannot mutate the game")
	diver.global_position = camp + Vector3(0, 0, 2)
	diver.chest.add_item("driftwood", 6)
	diver.chest.add_item("plant_fiber", 6)
	diver.chest.add_item("rubber", 6)
	_check(not diver.craft_recipe("craft_raft")["ok"], "Sail raft needs the captain’s chart in a new campaign")
	exp.charts[ExpeditionWorld.COASTAL_CHART] = true
	diver.collected_pickup_uids[ExpeditionWorld.COASTAL_SUPPLIES] = true
	_check(diver.craft_recipe("craft_raft")["ok"] and exp.raft_unlocked, "Workbench launches a sail raft after chart recovery")
	diver.global_position = world._dock_raft.position
	var raft_marker := world._dock_raft.get_node("sail_raft") as ExpeditionMarker
	_check(diver._interact_expedition(raft_marker) and exp.piloting, "Boarding attaches the player to the raft")
	var raft := world._dock_raft
	_check(is_zero_approx(diver.pitch) and is_zero_approx(angle_difference(diver.rotation.y, raft.rotation.y)), "Boarding levels the view along the bow")
	_check(raft.to_local(diver.position).x > 0.39, "Helm is clear of the sail's widest point")
	var before := world._dock_raft.position
	for i in 84:
		exp.sail(1.0 / 60.0, Vector2(0.0, -1.0), diver)
	_check(world._dock_raft.position.distance_to(before) > 3.0 and diver.global_position.distance_to(world._dock_raft.position) < 2.0, "Sailing moves the player and hull within the water")
	diver._rotate_look(Vector2(0.3, 0.1) / diver.mouse_sensitivity)
	var heading := raft.rotation.y
	var look_offset := angle_difference(heading, diver.rotation.y)
	exp.sail(0.1, Vector2.RIGHT, diver)
	_check(absf(angle_difference(heading, raft.rotation.y)) > 0.1 and is_equal_approx(look_offset, angle_difference(raft.rotation.y, diver.rotation.y)), "Turning the hull preserves the player's independent look angle")
	for target in [Vector2(171, -20), GameConfig.NORTHEAST_ISLAND, Vector2(282, -103), Vector2(260, 190), GameConfig.SOUTH_ISLAND]:
		var short := Vector2(world._dock_raft.position.x, world._dock_raft.position.z)
		var direction: Vector2 = target - short
		world._dock_raft.rotation.y = atan2(-direction.x, -direction.y)
		for i in ceili(direction.length() / 9.7 * 60.0):
			exp.sail(1.0 / 60.0, Vector2(0.0, -1.0), diver)
		short = Vector2(world._dock_raft.position.x, world._dock_raft.position.z)
		var coast: bool = target in [GameConfig.NORTHEAST_ISLAND, GameConfig.SOUTH_ISLAND]
		_check(short.distance_to(target) < (54.0 if coast else 14.0), "Continuous travel reaches waypoint %s (%.1f m)" % [target, short.distance_to(target)])
	_check(diver.near_station("raft") and exp.cargo != diver.chest, "Raft cargo is available and separate from island storage")
	exp.cargo.add_item("iron_scrap", 1)
	exp.leave_raft(diver)

	_check(not diver.craft_recipe("craft_tank_mk2")["ok"], "Tank upgrade blocks before the observatory blueprint")
	var chart := exp.get_node("observatory_blueprint") as ExpeditionMarker
	_aim(diver, chart.position + Vector3(0, -0.65, 2), chart.position)
	await physics_frame
	_check(diver.try_interact_targeted() and exp.charts.has("observatory_blueprint"), "Observatory blueprint collectible via actual interact ray")
	diver.global_position = camp + Vector3(0, 0, 2)
	diver.chest.add_item("cutter_module", 1)
	diver.chest.add_item("iron_scrap", 4)
	diver.chest.add_item("copper_scrap", 10)
	diver.chest.add_item("quartz_crystal", 4)
	_check(diver.craft_recipe("craft_tank_mk2")["ok"] and diver.survival.max_tank_air_seconds == 220.0, "Blueprint enables the larger air tank")
	_check(diver.craft_recipe("craft_dive_cutter")["ok"] and diver.craft_recipe("craft_thermal_cutter")["ok"], "Thermal cutter upgrades the rescue-module cutter")

	var hatch := exp.thermal_hatch
	_aim(diver, hatch.to_global(Vector3(0, -1.35, 2.25)), hatch.global_position)
	await physics_frame
	diver.select_cutter_tool()
	diver._update_look_ray()
	for i in 140:
		diver._step_cutting(1.0 / 60.0, true)
	_check(hatch.is_cut, "Holding the thermal cutter opens the actual freighter collision gate")
	diver._step_cutting(0.02, false)
	var blueprint := exp.get_node("pressure_blueprint") as ExpeditionMarker
	_aim(diver, blueprint.position + Vector3(0.0, -0.9, 1.7), blueprint.position)
	await physics_frame
	_check(diver.try_interact_targeted() and exp.charts.has("pressure_blueprint"), "Pressure suit plans are reachable inside the freighter")
	diver._update_look_ray()
	_check("[J]" in diver.current_prompt and not "Lấy" in diver.current_prompt, "Collected plans point to the journal")
	var exit_hatch := exp.return_hatch
	_aim(diver, exit_hatch.to_global(Vector3(0, -1.38, 1.8)), exit_hatch.global_position)
	await physics_frame
	_check(diver.try_interact_targeted() and exit_hatch.is_cut, "Interior latch opens the second exit")

	diver.global_position = camp + Vector3(0, 0, 2)
	diver.chest.add_item("components", 2)
	diver.chest.add_item("battery", 1)
	diver.is_submerged = true
	diver.survival.tank_air_seconds = 65.0
	diver.global_position = ExpeditionWorld.REEF_VENT - Vector3.UP * 1.4
	exp.step(0.02, diver)
	_check(is_equal_approx(diver.survival.tank_air_seconds, 92.0), "Outer reef vent partially refills the tank")
	exp.step(0.02, diver)
	_check(is_equal_approx(diver.survival.tank_air_seconds, 92.0), "Outer reef vent cannot be spammed while it recovers")

	diver.global_position = camp + Vector3(0, 0, 2)
	diver.chest.add_item("driftwood", 2)
	_check(diver.craft_recipe("craft_fish_spear")["ok"], "Workbench can craft a fishing spear from flint and plant fiber")
	diver.select_harvest_tool(8)
	var swimmer := world.fish[0]
	var fish_at := Vector3(19.03, -1.35, 5.0)
	swimmer.position = fish_at
	_aim(diver, fish_at - Vector3(3.15, 1.4, 0.0), fish_at)
	await physics_frame
	diver._catch_cooldown = 0.0
	_check(diver.try_catch_fish() and diver.bag.count_item("raw_fish") == 1 and not swimmer.visible,
		"Spearfishing lands a real ray hit beyond bare-hand reach")
	diver.global_position = camp + Vector3(0, 0, 2)
	_check(diver.craft_recipe("craft_dive_knife")["ok"], "Workbench can craft the diving knife from starter flint and reef copper")
	diver.select_harvest_tool(9)
	var predator := exp._predator
	predator.position = Vector3(100.0, -16.0, 24.1)
	_aim(diver, predator.position + Vector3(0, -1.4, 2.0), predator.position)
	await physics_frame
	diver._catch_cooldown = 0.0
	_check(diver.try_harvest() and exp._predator_hold > 7.0, "Aimed diving knife drives the predator away")
	diver.global_position = Vector3(166.0, -48.4, 44.0)
	var health := diver.survival.health
	diver._physics_process(0.1)
	_check(diver.survival.health < health, "Diving past 42 m without a suit costs health")

	diver.global_position = camp + Vector3(0, 0, 2)
	_check(diver.craft_recipe("craft_deep_suit")["ok"], "The research bench crafts a suit from freighter salvage")
	diver.global_position = Vector3(166.0, -48.4, 44.0)
	health = diver.survival.health
	diver._physics_process(0.1)
	_check(is_equal_approx(diver.survival.health, health), "Crafted pressure suit prevents deep pressure damage")

	diver.bag.add_item("nav_buoy", 2)
	diver.is_submerged = true
	diver.global_position = Vector3(167, -48, 45)
	_check(diver.try_deploy_buoy() and exp.buoys.size() == 1, "Deployed cave buoy has a stored chart position")
	var the_core: PickupItem
	for item in world.world_items:
		if item.uid == "deep_signal_core":
			the_core = item
	_aim(diver, the_core.position + Vector3(-1.8, 0.19, 0), the_core.position)
	diver.set_physics_process(true)
	for i in 12:
		await physics_frame
	diver.set_physics_process(false)
	_check(diver.try_interact_targeted() and diver.bag.count_item("signal_core") == 1, "Cave core is reachable with collision enabled")

	diver._respawn_at_beach()
	_check(diver.bag.count_item("signal_core") == 0 and diver.unlocked_gear.has("deep_suit") and exp.caches.size() == 2,
		"Offshore death retains gear but leaves the signal core in a separate recovery marker")

	var data := diver.serialize_all()
	_check(SaveManager.save_state(data), "Expanded campaign is accepted by the version 2 save writer")
	diver.deserialize_all(SaveManager.load_state())
	_check(exp.thermal_hatch.is_cut and exp.return_hatch.is_cut and exp.buoys.size() == 1 and exp.cargo.count_item("iron_scrap") == 1 and exp.deposits["home_palm_0"].health == 0,
		"Expanded state restores hatch flags, buoys, cargo and harvest health")
	_check(exp.caches.size() == 2 and (exp.caches[0].get_meta("storage") as InventoryContainer).count_item("nav_buoy") == 1, "Floating recovery bag contents restore exactly")
	var core_cache := diver._pending_core_cache()
	_check(core_cache != null and core_cache.position.y > 0.0 and diver.get_hud_state()["objective_target_name"] == "Phao Lõi tín hiệu",
		"Priority core cache survives saves and is the next destination")
	if core_cache:
		diver.global_position = core_cache.global_position + Vector3(0.0, -0.8, 1.8)
		diver.recovery_cache = core_cache
		_check(diver.transfer_storage("recovery", true, 0, 1)["ok"], "Returning to the cache recovers the unique core")
	var tower := world.signal_tower
	_aim(diver, tower.position + Vector3(0, 0.3, 3), tower.position + Vector3.UP * 1.15)
	await physics_frame
	_check(diver.try_interact_targeted() and diver.quest.signal_repaired, "Deep core repairs the original tower")
	var old := data.duplicate(true)
	old.erase("expedition_enabled")
	old.erase("expedition")
	_check(SaveManager.save_state(old), "A v2 save with no expansion keys remains valid")
	diver.deserialize_all(SaveManager.load_state())
	var legacy_core: PickupItem
	for pickup in world.world_items:
		if pickup.item_id == "signal_core":
			legacy_core = pickup
	_check(world.legacy_route and legacy_core != null and legacy_core.position.x < 60.0, "An older save retains the original near-shore objective")
	SaveManager.cleanup_test_run("expedition_suite")
	print("EXPEDITION_SUMMARY: passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _aim(diver: FirstPersonDiver, feet: Vector3, target: Vector3) -> void:
	diver.global_position = feet
	var direction := target - diver.head_pivot.global_position
	diver.rotation.y = atan2(-direction.x, -direction.z)
	diver.pitch = atan2(direction.y, Vector2(direction.x, direction.z).length())
	diver.head_pivot.rotation.x = diver.pitch


func _check(ok: bool, message: String) -> void:
	if ok:
		_passed += 1
		print("[PASS] ", message)
	else:
		_failed += 1
		printerr("[FAIL] ", message)
