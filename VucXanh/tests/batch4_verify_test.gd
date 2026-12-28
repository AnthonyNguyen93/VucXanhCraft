extends SceneTree

## Batch 4 verify: cargo freighter + deep cave guidance (90-120 min leg).
## Checks thermal cutter / deep suit recipes and costs, freighter loot totals,
## O2 budgets at 33 m and ~55 m, pressure damage without a suit, cave branch
## geometry (core right branch, Titan/crystal left branch, vent at entrance),
## and that the expedition objective texts point the player at the south
## freighter door, the research bench, and the cave with a full tank.

var _passed := 0
var _failed := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	SaveManager.configure_test_run("batch4_suite")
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

	var thermal: Dictionary = GameConfig.RECIPES["craft_thermal_cutter"]
	var thermal_ing: Dictionary = thermal["ingredients"]
	_check(int(thermal_ing.get("iron_scrap", 0)) == 2 and int(thermal_ing.get("copper_scrap", 0)) == 2 and int(thermal_ing.get("quartz_crystal", 0)) == 1, "Thermal cutter costs 2 iron + 2 copper + 1 quartz")
	_check(String(thermal.get("requires_gear", "")) == "dive_cutter" and String(thermal.get("station", "")) == "workbench", "Thermal cutter upgrades the dive cutter at the workbench")

	var suit: Dictionary = GameConfig.RECIPES["craft_deep_suit"]
	var suit_ing: Dictionary = suit["ingredients"]
	_check(int(suit_ing.get("components", 0)) == 2 and int(suit_ing.get("battery", 0)) == 1 and int(suit_ing.get("rubber", 0)) == 2, "Deep suit costs 2 components + 1 battery + 2 rubber")
	_check(String(suit.get("blueprint", "")) == "pressure_blueprint" and String(suit.get("station", "")) == "research", "Deep suit is gated by the freighter pressure blueprint at the research bench")
	var research: Dictionary = GameConfig.BUILD_PIECES["research"]
	var research_cost: Dictionary = research["cost"]
	_check(int(research_cost.get("driftwood", 0)) == 4 and int(research_cost.get("copper_scrap", 0)) == 1 and int(research_cost.get("quartz_crystal", 0)) == 1, "Research bench costs 4 driftwood + 1 copper + 1 quartz")

	var batteries := 0
	var components := 0
	var core_at := Vector3.ZERO
	for item in world.world_items:
		if item.uid == "freighter_cell":
			batteries += item.qty
		if item.uid == "freighter_parts":
			components += item.qty
		if item.uid == "deep_signal_core":
			core_at = item.position
	_check(batteries == 2 and components == 3, "Freighter hold has 2 batteries + 3 components (got %d + %d)" % [batteries, components])
	_check(batteries >= 1 and components >= 2, "Freighter loot covers the deep suit exactly once over")
	_check(exp.thermal_hatch.required_gear == "thermal_cutter", "Freighter south door needs the thermal cutter")
	_check(exp.return_hatch.required_gear == "inside", "Freighter north latch only opens from inside the hold")
	_check(is_equal_approx(LockedHatch.CUT_SECONDS, 2.2), "Cutting a hatch takes a continuous 2.2 s hold")
	_check(core_at != Vector3.ZERO and absf(core_at.x - 186.0) < 1.0 and absf(core_at.z - 49.0) < 1.0, "Signal core sits at the far end of the cave right branch (186, 49)")

	var titan := 0
	var crystal := 0
	for key: String in exp.deposits.keys():
		var node := exp.deposits[key] as HarvestNode
		if key.begins_with("deep_titan_"):
			_check(node.tier == 2, "Titan vein %s is tier 2 (needs alloy pick)" % key)
			_check(absf(node.position.z - 41.0) < 1.0, "Titan vein %s is on the cave left branch (z ~41)" % key)
			titan += int(node.yield_items.get("titanium", 0))
		if key.begins_with("deep_crystal_"):
			_check(node.tier == 2, "Deep crystal vein %s is tier 2 (needs alloy pick)" % key)
			_check(absf(node.position.z - 49.5) < 1.0, "Deep crystal vein %s is on the cave right branch (z ~49.5)" % key)
			crystal += int(node.yield_items.get("deep_crystal", 0))
	_check(titan == 6, "Cave Titan veins hold 6 titanium total (got %d)" % titan)
	_check(crystal == 6, "Cave crystal veins hold 6 deep crystals total (got %d)" % crystal)
	var ballast: Dictionary = GameConfig.RECIPES["craft_trim_ballast"]
	_check(int(Dictionary(ballast["ingredients"]).get("titanium", 0)) == 2 and int(Dictionary(ballast["ingredients"]).get("deep_crystal", 0)) == 1, "Trim ballast is the only Titan/crystal craft (optional, not needed for the core)")

	var vent := exp.cave_vent
	_check(vent != Vector3.ZERO and Vector2(vent.x, vent.z).distance_to(ExpeditionWorld.SITES["cave"]) < 6.0, "Cave air vent sits at the cave entrance (%.1f m from the site marker)" % Vector2(vent.x, vent.z).distance_to(ExpeditionWorld.SITES["cave"]))
	var reef_vent: Vector3 = ExpeditionWorld.REEF_VENT
	_check(Vector2(reef_vent.x, reef_vent.z).distance_to(GameConfig.OUTER_REEF) < 5.0, "Outer reef vent sits at the reef, on the way to the freighter")

	var total_mk2 := GameConfig.TANK_AIR_MK2_SECONDS + GameConfig.BREATH_HOLD_MAX_SECONDS
	var total_base := GameConfig.TANK_AIR_BASE_SECONDS + GameConfig.BREATH_HOLD_MAX_SECONDS
	var drain33 := SurvivalModel.air_use_per_second_at_depth(33.0)
	var drain55 := SurvivalModel.air_use_per_second_at_depth(55.0)
	_check(is_equal_approx(drain33, 2.485), "O2 drain at 33 m is 2.485/s (got %.3f)" % drain33)
	_check(total_mk2 / drain33 > 90.0 and total_mk2 / drain33 < 110.0, "Full mk2 tank lasts ~%.0f s underwater at 33 m (freighter trip)" % (total_mk2 / drain33))
	_check(total_base / drain33 < 65.0, "Base 120 s tank lasts only ~%.0f s at 33 m (mk2 is required, not optional)" % (total_base / drain33))
	_check(is_equal_approx(drain55, 3.475), "O2 drain at 55 m is 3.475/s (got %.3f)" % drain55)
	_check(total_mk2 / drain55 > 65.0 and total_mk2 / drain55 < 80.0, "Full mk2 tank lasts ~%.0f s underwater at 55 m (cave trip)" % (total_mk2 / drain55))

	diver.global_position = Vector3(166.0, -48.4, 44.0)
	var health := diver.survival.health
	diver._physics_process(0.1)
	_check(diver.survival.health < health, "Diving past 42 m without a suit costs health (%.1f -> %.1f)" % [health, diver.survival.health])
	diver.unlocked_gear["deep_suit"] = true
	health = diver.survival.health
	diver._physics_process(0.1)
	_check(is_equal_approx(diver.survival.health, health), "Deep suit prevents pressure damage at depth")

	var buoy_recipe: Dictionary = GameConfig.RECIPES["craft_buoy"]
	_check(String(buoy_recipe.get("benefit", "")).contains("[G]"), "Buoy recipe says it is deployed with [G], not [Tab]")
	_check(int(Dictionary(buoy_recipe["ingredients"]).get("rubber", 0)) == 1, "Buoys cost 1 rubber per craft (x2)")

	exp.set_raft(true)
	exp.charts["survey_journal"] = true
	exp.charts["observatory_blueprint"] = true
	diver.unlocked_gear["thermal_cutter"] = true
	var freighter_obj: Dictionary = diver._expedition_objective()
	var freighter_text := String(freighter_obj.get("text", ""))
	var ship_entry: Vector2 = freighter_obj.destination
	_check(freighter_obj.target == "Tàu Hàng" and ship_entry.distance_to(Vector2(127, 33.3)) < 0.4, "Compass points just outside the south door")
	_check(_clear_descent(world, ship_entry, 33), "No collapsed deck over the freighter approach")
	_check(not _clear_descent(world, ExpeditionWorld.SITES["freighter"], 33), "The ship centre is covered by a deck")
	_check(freighter_text.contains("[5]") and freighter_text.contains("2,2"), "Freighter objective names cutter slot [5] and the 2.2 s hold")
	_check(freighter_text.contains("chốt phía Bắc") and freighter_text.contains("Bọt khí"), "Freighter objective names the north escape latch and the reef vent")
	exp.charts["pressure_blueprint"] = true
	diver.unlocked_gear.erase("deep_suit")
	var suit_obj: Dictionary = diver._expedition_objective()
	var suit_text := String(suit_obj.get("text", ""))
	_check(suit_text.contains("Bàn nghiên cứu") and suit_text.contains("[G]"), "Deep suit objective names the research bench and buoy key [G], not [Tab] as the deploy key")
	_check(suit_text.contains("gỗ trôi 4"), "Deep suit objective lists the research bench cost")
	diver.unlocked_gear["deep_suit"] = true
	var cave_obj: Dictionary = diver._expedition_objective()
	var cave_text := String(cave_obj.get("text", ""))
	var cave_entry: Vector2 = cave_obj.destination
	_check(cave_obj.target == "Hang Ngầm" and cave_entry.distance_to(Vector2(156, 48)) < 0.4, "Compass points outside the west cave mouth")
	_check(_clear_descent(world, cave_entry, 50), "No ceiling above the cave approach")
	_check(not _clear_descent(world, ExpeditionWorld.SITES["cave"], 50), "The cave centre is covered by rock")
	_check(cave_text.contains("55") and cave_text.contains("42 giây"), "Full base tank and lungs give 42 s at 55 m")
	diver.survival.set_tank_capacity(GameConfig.TANK_AIR_MK2_SECONDS)
	_check("71 giây" in diver._expedition_objective().text, "Full mk2 tank and lungs give 71 s at 55 m")
	diver.unlocked_gear["trim_ballast"] = true
	_check("83 giây" in diver._expedition_objective().text, "Trim ballast extends that to 83 s")
	_check(cave_text.contains("nhánh phải") and cave_text.contains("không bắt buộc"), "Cave objective names the right branch for the core and says Titan/crystal are optional")

	SaveManager.cleanup_test_run("batch4_suite")
	print("BATCH4_SUMMARY: passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _clear_descent(world: IslandReefWorld, p: Vector2, depth: float) -> bool:
	var query := PhysicsRayQueryParameters3D.create(Vector3(p.x, 0, p.y), Vector3(p.x, -depth, p.y), 1)
	return world.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _check(ok: bool, message: String) -> void:
	if ok:
		_passed += 1
		print("[PASS] ", message)
	else:
		_failed += 1
		printerr("[FAIL] ", message)
