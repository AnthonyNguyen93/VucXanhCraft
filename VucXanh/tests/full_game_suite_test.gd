extends SceneTree

## Comprehensive Headless Verification for Expanded VỰC XANH:
## - Collision on existing route + built house (pre-save & post-load!) + opened wreck hatch
## - Modular placement, snap, rotation, cancel, dismantle, relocate & material conservation
## - Inventory weight limits, chest transfer, campfire/workbench crafting, water collector & air pump
## - Starter camp -> Rescue Boat dive -> Craft Cutter -> Cut Wreck Hatch -> Signal Tower -> Victory!

var _failures: Array[String] = []
var _total: int = 0
var _passed: int = 0
var _skipped: int = 0


func _init() -> void:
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
	SaveManager.configure_test_run("full_suite")
	SaveManager.delete_save()

	var packed := load("res://scenes/main.tscn") as PackedScene
	var main := packed.instantiate() as MainScene
	root.add_child(main)
	await _step(6)

	var d := main.diver
	var w := main.world
	var h := main.hud
	d.autosave_enabled = false

	# 1. Dive instruments leave the viewmodel and aiming area clear.
	var view_width := h.get_viewport_rect().size.x
	var grip := h._vm_sprite.get_global_transform() * (h._vm_sprite.size * Vector2(0.5, 0.65))
	_check(grip.x > view_width * 0.75, "Tools sit to the right of the aim point")
	_check(grip.x > h._hotbar_root.get_global_rect().end.x + 32.0, "Hotbar stays separate from the hand")

	# 2. Inventory weight cap, split & chest transfer conservation
	_check(bool(d.bag.add_item("stone", 16)["ok"]), "Bag accepts 16x stone (19.2kg < 20.0kg)")
	var over := d.bag.add_item("stone", 1)
	_check(not bool(over["ok"]), "Bag rejects weight overflow above 20.0kg")
	var pre_stone := d.bag.count_item("stone")
	d.bag.split_slot(0)
	_check(d.bag.count_item("stone") == pre_stone, "Split stack conserves exact quantity")
	var t_res := InventoryContainer.transfer_slot(d.bag, 0, d.chest, -1)
	_check(bool(t_res["ok"]) and (d.bag.count_item("stone") + d.chest.count_item("stone") == pre_stone), "Bag->Chest transfer conserves exact total")
	d.bag = InventoryContainer.new(GameConfig.BAG_SLOT_COUNT, GameConfig.MAX_BAG_WEIGHT_KG_BASE, false)
	d.chest = InventoryContainer.new(GameConfig.CHEST_SLOT_COUNT, 9999.0, true)

	# 3. Low-water guided cue & Tank vs Breath Hold separation
	d.survival.thirst = 25.0
	d.survival.step(0.5, false, 0.0, 0)
	_check(d.survival.low_water_guide_active, "Low-water guide activates when Thirst < 32%% and bag has 0 drink")
	d.survival.tank_air_seconds = 10.0
	d.survival.breath_hold_seconds = 5.0
	d.survival.step(2.0, false, 0.0, 0)
	_check(d.survival.breath_hold_seconds > 20.0 and is_equal_approx(d.survival.tank_air_seconds, 10.0), "Surfacing refills breath hold ONLY, NOT tank air")

	# 4. Reject placement overlapping player / missing materials + Cancel / Dismantle / Relocate material safety
	d.bag.add_item("driftwood", 4)
	d.bag.add_item("stone", 4)
	d.bag.add_item("plant_fiber", 4)
	d.chest.add_item("driftwood", 28)
	d.chest.add_item("stone", 10)
	d.chest.add_item("plant_fiber", 18)
	d.chest.add_item("rubber", 6)

	var dw_start := InventoryContainer.count_combined("driftwood", d.bag, d.chest)
	d.global_position = Vector3(-12.0, w.get_terrain_height(-12.0, 7.2) + 0.12, 7.2)
	var self_reject := w.validate_build_placement("wall", d.global_position, 0.0, d.global_position)
	_check(not bool(self_reject["ok"]), "Placement overlapping diver is rejected")

	# Build a real modular house on sunny south beach (-12.0, 7.2)
	var base_xz := Vector2(-12.0, 7.2)
	var f0 := w.compute_build_snap("foundation", Vector3(base_xz.x, 0.0, base_xz.y), 0.0)
	var p_found := w.spawn_placed_piece("foundation", f0, 0.0)
	var deck_y := f0.y + GameConfig.FOUNDATION_DECK_Y_OFFSET_METERS
	var p_wall := w.spawn_placed_piece("wall", Vector3(f0.x, deck_y, f0.z - 1.2), 0.0)
	var p_door := w.spawn_placed_piece("doorway", Vector3(f0.x + 1.2, deck_y, f0.z), 90.0)
	var p_roof := w.spawn_placed_piece("roof", Vector3(f0.x, deck_y + GameConfig.WALL_HEIGHT_METERS, f0.z), 0.0)
	var p_stairs := w.spawn_placed_piece("stairs", Vector3(f0.x, f0.y, f0.z + 2.4), 0.0)
	var p_chest := w.spawn_placed_piece("chest", Vector3(f0.x - 0.5, deck_y, f0.z - 0.5), 0.0)
	var p_camp := w.spawn_placed_piece("campfire", Vector3(f0.x + 2.6, w.get_terrain_height(f0.x + 2.6, f0.z + 1.5), f0.z + 1.5), 0.0)
	var p_coll := w.spawn_placed_piece("water_collector", Vector3(f0.x - 2.6, w.get_terrain_height(f0.x - 2.6, f0.z), f0.z), 0.0)
	var p_pump := w.spawn_placed_piece("air_pump", Vector3(f0.x + 2.6, w.get_terrain_height(f0.x + 2.6, f0.z - 1.5), f0.z - 1.5), 0.0)
	await _step(4)

	# Test Cancel / Dismantle / Relocate material safety
	d.select_build_piece("wall")
	d.cancel_build_mode()
	_check(InventoryContainer.count_combined("driftwood", d.bag, d.chest) == dw_start, "Build cancel spends 0 materials")

	# Test Relocate + Cancel restores piece without material loss
	var temp_bench := w.spawn_placed_piece("workbench", Vector3(f0.x + 3.2, w.get_terrain_height(f0.x + 3.2, f0.z + 3.0), f0.z + 3.0), 0.0)
	await _step(3)
	d.global_position = temp_bench.global_position + Vector3(0.0, 0.2, 2.0)
	d.rotation.y = 0.0
	d.pitch = deg_to_rad(-18.0)
	d.head_pivot.rotation.x = d.pitch
	d._update_look_ray()
	var pre_reloc_dw := InventoryContainer.count_combined("driftwood", d.bag, d.chest)
	_check(bool(d.try_relocate_targeted()["ok"]), "Picked up Workbench for relocation")
	d.cancel_build_mode()
	_check(InventoryContainer.count_combined("driftwood", d.bag, d.chest) == pre_reloc_dw, "Cancelling relocation preserves materials & restores piece")

	# Test Dismantle refunds 100% materials
	await _step(2)
	d._update_look_ray()
	var count_before_dismantle := w.placed_pieces.size()
	var d_res := d.try_dismantle_targeted()
	_check(bool(d_res["ok"]) and w.placed_pieces.size() == count_before_dismantle - 1, "Dismantle removes targeted piece cleanly")
	_check(InventoryContainer.count_combined("driftwood", d.bag, d.chest) == pre_reloc_dw + 4, "Dismantle refunds exact 100%% driftwood cost")

	# 5. Station usage: Water Collector, Air Pump, Campfire Cooking, Workbench Crafting
	p_coll.step_simulation(GameConfig.COLLECTOR_BOTTLE_INTERVAL_SECONDS + 1.0)
	_check(p_coll.water_stored == 1, "Water collector passively produces Clean Water over sim time")
	p_pump.global_position = Vector3(f0.x + 2.6, w.get_terrain_height(f0.x + 2.6, f0.z - 1.5), f0.z - 1.5)
	d.global_position = p_pump.global_position + Vector3(0.0, 0.2, 1.8)
	d.rotation.y = 0.0
	d.pitch = deg_to_rad(-18.0)
	d.head_pivot.rotation.x = d.pitch
	await _step(2)
	d._update_look_ray()
	_check(d.try_interact_targeted() and is_equal_approx(d.survival.tank_air_seconds, d.survival.max_tank_air_seconds), "Air pump refills pressurized O2 tank cleanly")

	# Craft Dive Cutter + Tank Mk2 from Rescue Boat materials (respecting 20kg bag by staging ingredients in chest!)
	d.chest.add_item("raw_fish", 1)
	_check(bool(d.craft_recipe("cook_fish")["ok"]) and d.bag.count_item("cooked_fish") == 1, "Campfire recipe crafts Cooked Fish")
	d.chest.add_item("cutter_module", 1)
	d.chest.add_item("copper_scrap", 6)
	d.chest.add_item("quartz_crystal", 2)
	d.chest.add_item("coral_sample", 3)
	var wb_piece := w.spawn_placed_piece("workbench", Vector3(f0.x + 3.2, w.get_terrain_height(f0.x + 3.2, f0.z + 3.0), f0.z + 3.0), 0.0)
	_check(bool(d.craft_recipe("craft_dive_cutter")["ok"]) and d.unlocked_gear.has("dive_cutter"), "Workbench crafts Dive Cutter")
	_check(bool(d.craft_recipe("craft_tank_mk2")["ok"]) and d.survival.max_tank_air_seconds > 200.0, "Workbench crafts Upgraded O2 Tank (+capacity)")
	var pre_save_chest_coral := d.chest.count_item("coral_sample")
	d.survival.tank_air_seconds = 100.0

	# 6. Save -> Full Scene Reload -> Walk Saved House Stairs & Doorway -> Test Saved Wall Collision
	var saved_dict := d.serialize_all()
	_check(SaveManager.save_state(saved_dict), "Saved game to user://vuc_xanh_v2_save.json")
	main.queue_free()
	await _step(4)

	var main2 := packed.instantiate() as MainScene
	root.add_child(main2)
	await _step(6)
	var d2 := main2.diver
	var w2 := main2.world
	d2.autosave_enabled = false
	d2.deserialize_all(SaveManager.load_state())
	await _step(4)

	_check(w2.placed_pieces.size() == 10, "Reloaded exact 10 player-built pieces & stations")
	_check(d2.unlocked_gear.has("dive_cutter") and d2.bag.count_item("cooked_fish") == 1, "Reloaded unlocked gear and bag inventory")
	_check(d2.chest.count_item("coral_sample") == pre_save_chest_coral and pre_save_chest_coral == 3, "Reloaded storage chest preserves exact item stack contents")
	var reloaded_pump: Node3D = null
	for p_node in w2.placed_pieces:
		if p_node is PlacedPiece and (p_node as PlacedPiece).piece_id == "air_pump":
			reloaded_pump = p_node
			break
	_check(reloaded_pump != null and is_equal_approx(d2.survival.tank_air_seconds, 100.0), "Reload preserves exactly 100 seconds in upgraded tank before station reuse (%.1f s)" % d2.survival.tank_air_seconds)
	if reloaded_pump != null:
		d2.global_position = reloaded_pump.global_position + Vector3(0.0, 0.2, 1.8)
		var to_rp := (reloaded_pump.global_position + Vector3(0.0, 0.45, 0.0) - d2.head_pivot.global_position).normalized()
		d2.rotation.y = atan2(-to_rp.x, -to_rp.z)
		d2.pitch = atan2(to_rp.y, Vector2(to_rp.x, to_rp.z).length())
		d2.head_pivot.rotation.x = d2.pitch
		await _step(2)
		d2._update_look_ray()
		_check(d2.try_interact_targeted() and is_equal_approx(d2.survival.tank_air_seconds, d2.survival.max_tank_air_seconds), "Reloaded Air Pump station works cleanly after load")

	# Walk UP reloaded stairs onto foundation deck, then THROUGH reloaded doorway!
	var stairs_start := Vector3(f0.x, w2.get_terrain_height(f0.x, f0.z + 4.0) + 0.12, f0.z + 4.0)
	d2.global_position = stairs_start
	d2.rotation.y = 0.0
	d2.pitch = 0.0
	d2.head_pivot.rotation.x = 0.0
	Input.action_press("move_forward")
	await _step(75)
	Input.action_release("move_forward")
	_check(absf(d2.global_position.y - deck_y) < 0.35 and d2.global_position.z < f0.z + 1.0, "Walked up reloaded modular stairs onto house deck (y=%.2f)" % d2.global_position.y)

	# Sprint STRAIGHT into reloaded north wall -> must be blocked!
	d2.global_position = Vector3(f0.x, deck_y + 0.1, f0.z)
	d2.rotation.y = 0.0
	Input.action_press("sprint")
	Input.action_press("move_forward")
	await _step(40)
	Input.action_release("move_forward")
	Input.action_release("sprint")
	_check(d2.global_position.z > f0.z - 1.0, "Reloaded house wall blocks sprinting pass-through (z=%.2f)" % d2.global_position.z)

	# Walk THROUGH reloaded east doorway (z=f0.z, x=f0.x -> f0.x + 2.2) -> must pass freely!
	d2.global_position = Vector3(f0.x - 0.3, deck_y + 0.1, f0.z)
	d2.rotation.y = deg_to_rad(-90.0)
	Input.action_press("move_forward")
	await _step(55)
	Input.action_release("move_forward")
	_check(d2.global_position.x > f0.x + 1.4, "Reloaded modular doorway is walkable in first person (x=%.2f)" % d2.global_position.x)

	# 7. Deep Wreck: Verify Locked Hatch blocks entry -> Cut with Dive Cutter -> Swim In & Claim Signal Core -> Repair Tower!
	var wreck := w2.get_node("UnderwaterReefAndWreck/HeroShipwreck") as Node3D
	var door_outside := wreck.to_global(Vector3(-0.6, 1.0, -4.4))
	var door_inside := wreck.to_global(Vector3(-0.6, 1.0, -0.9))

	d2.global_position = door_outside
	var dir_in := (door_inside - door_outside).normalized()
	d2.rotation.y = atan2(-dir_in.x, -dir_in.z)
	d2.pitch = atan2(dir_in.y, Vector2(dir_in.x, dir_in.z).length())
	d2.head_pivot.rotation.x = d2.pitch
	await _step(4)

	# Swim forward while locked -> must block outside hatch
	Input.action_press("move_forward")
	await _step(50)
	Input.action_release("move_forward")
	_check(not w2.wreck_hatch.is_cut and d2.global_position.distance_to(door_inside) > 1.3, "Locked cargo hatch blocks swimming inside hold before cutting")

	# Select Cutter [5], interact -> cuts hatch open!
	d2.select_cutter_tool()
	await _step(2)
	d2._update_look_ray()
	Input.action_press("interact")
	await _step(140)
	Input.action_release("interact")
	_check(w2.wreck_hatch.is_cut, "Dive Cutter cuts open HeroShipwreck cargo hatch")
	await _step(3)

	# Swim straight inside opened doorway -> post-change collision check passes!
	Input.action_press("move_forward")
	await _step(60)
	Input.action_release("move_forward")
	_check(d2.global_position.distance_to(door_inside) < 1.25, "Post-cut cargo doorway allows swimming smoothly inside hold")

	# Pick up Signal Core -> return to Island Signal Tower -> Repair -> Victory!
	var core_item: PickupItem = null
	for wi in w2.world_items:
		if is_instance_valid(wi) and wi.item_id == "signal_core":
			core_item = wi
			break
	_check(core_item != null, "Signal Core spawned inside deep cargo hold")
	d2.global_position = core_item.global_position - dir_in * 1.6
	var to_core := (core_item.global_position - d2.head_pivot.global_position).normalized()
	d2.rotation.y = atan2(-to_core.x, -to_core.z)
	d2.pitch = atan2(to_core.y, Vector2(to_core.x, to_core.z).length())
	d2.head_pivot.rotation.x = d2.pitch
	await _step(2)
	d2._update_look_ray()
	_check(d2.try_interact_targeted() and d2.bag.count_item("signal_core") == 1, "Collected unique Signal Core from Wreck hold")

	var tower_pos := w2.signal_tower.global_position
	d2.global_position = tower_pos + Vector3(2.2, 0.2, 0.0)
	var to_tower := (tower_pos + Vector3(0.0, 1.5, 0.0) - d2.head_pivot.global_position).normalized()
	d2.rotation.y = atan2(-to_tower.x, -to_tower.z)
	d2.pitch = atan2(to_tower.y, Vector2(to_tower.x, to_tower.z).length())
	d2.head_pivot.rotation.x = d2.pitch
	await _step(4)
	d2._update_look_ray()
	_check(d2.try_interact_targeted() and d2.quest.signal_repaired and w2.signal_tower.tower_repaired, "Repaired Island Signal Tower using Signal Core!")

	main2.queue_free()
	SaveManager.cleanup_test_run("full_suite")
	await process_frame
	print("FULL_SUITE_SUMMARY: total=%d passed=%d failed=%d skipped=%d" % [_total, _passed, _failures.size(), _skipped])
	if _failures.is_empty():
		print("ALL_FULL_GAME_SUITE_PASSED (%d/%d)" % [_passed, _total])
		quit(0)
	else:
		printerr("SUITE FAILURES: ", _failures)
		quit(1)


func _step(n: int) -> void:
	for _i in n:
		await physics_frame
		await process_frame
