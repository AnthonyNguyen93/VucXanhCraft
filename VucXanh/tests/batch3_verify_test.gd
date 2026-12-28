extends SceneTree

## Batch 3 verify: two-island expedition guidance (NE survey + South observatory).
## Checks distances, NE loot totals, blueprint recipe costs, and that the
## expedition objective points the player at the raft cargo and at the three
## blueprint crafts before the thermal cutter.

var _passed := 0
var _failed := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	SaveManager.configure_test_run("batch3_suite")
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

	var home := Vector2(-14.0, 0.0)
	var ne := GameConfig.NORTHEAST_ISLAND
	var south := GameConfig.SOUTH_ISLAND
	_check(absf(home.distance_to(ne) - 468.0) < 5.0, "Home to NE island is ~468 m (%.0f m)" % home.distance_to(ne))
	_check(absf(ne.distance_to(south) - 850.0) < 5.0, "NE to South island is the long leg, ~850 m (%.0f m)" % ne.distance_to(south))
	_check(absf(south.distance_to(home) - 449.0) < 5.0, "South island back home is ~449 m (%.0f m)" % south.distance_to(home))

	var crate_wood := 0
	var crate_iron := 0
	var crate_rubber := 0
	var haul_kg := 0.0
	var old_wood := 0
	for key: String in exp.deposits.keys():
		var node := exp.deposits[key] as HarvestNode
		if key.begins_with("salvage_"):
			_check(node.tier == 1, "Salvage crate %s is tier 1 (stone axe)" % key)
			crate_wood += int(node.yield_items.get("hardwood", 0))
			crate_iron += int(node.yield_items.get("iron_scrap", 0))
			crate_rubber += int(node.yield_items.get("rubber", 0))
			for id: String in node.yield_items:
				haul_kg += float(GameConfig.ITEMS[id].weight_kg) * float(node.yield_items[id])
		if key.begins_with("ironwood_"):
			_check(node.tier == 2, "Ironwood %s is tier 2 (needs iron axe)" % key)
			old_wood += int(node.yield_items.get("hardwood", 0))
	_check(crate_wood == 15 and crate_iron == 15, "NE salvage crates hold 15 hardwood + 15 iron (got %d + %d)" % [crate_wood, crate_iron])
	_check(old_wood == 25, "NE ironwood holds 25 hardwood (got %d)" % old_wood)
	_check(crate_rubber == 5 and is_equal_approx(haul_kg, 28.5), "NE crates include 5 rubber and weigh 28.5 kg with resin")
	_check(haul_kg > GameConfig.MAX_BAG_WEIGHT_KG_BASE, "Full NE crate haul is %.1f kg, over the %.0f kg base bag (raft cargo needed)" % [haul_kg, GameConfig.MAX_BAG_WEIGHT_KG_BASE])
	_check(GameConfig.RAFT_SLOT_COUNT == 8, "Raft cargo has 8 slots for the island haul")

	var deer := 0
	var boar_south := 0
	for key: String in exp.wildlife.keys():
		if key.begins_with("deer_north"):
			deer += 1
		if key.begins_with("boar_south"):
			boar_south += 1
	_check(deer == 3, "NE island has 3 deer to hunt (got %d)" % deer)
	_check(boar_south == 2, "South island has 2 boar near the blueprint deck (got %d)" % boar_south)
	_check(exp.get_node("survey_journal") != null, "Survey journal marker exists on NE island")
	_check(exp.get_node("observatory_blueprint") != null, "Observatory blueprint marker exists on South island")

	var rubber := 0
	var copper := 0
	for recipe_id in ["craft_tank_mk2", "craft_dive_fins", "craft_cargo_pack"]:
		var recipe: Dictionary = GameConfig.RECIPES[recipe_id]
		_check(String(recipe.get("blueprint", "")) == "observatory_blueprint", "%s is gated by the observatory blueprint" % recipe_id)
		rubber += int(Dictionary(recipe["ingredients"]).get("rubber", 0))
		copper += int(Dictionary(recipe["ingredients"]).get("copper_scrap", 0))
	_check(rubber == 6 and copper == 3, "All three blueprint crafts need 6 rubber + 3 copper total (got %d + %d)" % [rubber, copper])

	exp.set_raft(true)
	var survey_obj: Dictionary = diver._expedition_objective()
	_check(String(survey_obj.get("target", "")) == "Đảo Đông Bắc" and Vector2(survey_obj.get("destination", Vector2.ZERO)).distance_to(ne) < 1.0, "Survey objective compass points at NE island")
	_check(String(survey_obj.get("text", "")).contains("khoang bè [K]"), "Survey objective tells the player heavy loot goes in the raft cargo [K]")
	exp.charts["survey_journal"] = true
	var obs_obj: Dictionary = diver._expedition_objective()
	_check(String(obs_obj.get("target", "")) == "Đảo Đá Nam" and Vector2(obs_obj.get("destination", Vector2.ZERO)).distance_to(south) < 1.0, "Observatory objective compass points at South island")
	exp.charts["observatory_blueprint"] = true
	var thermal_obj: Dictionary = diver._expedition_objective()
	var thermal_text := String(thermal_obj.get("text", ""))
	_check(thermal_text.contains("Chân vịt") and thermal_text.contains("Bình khí lớn") and thermal_text.contains("Balo"), "Thermal objective tells the player to craft fins, big tank and pack first")
	_check(thermal_text.contains("Máy cắt nhiệt"), "Thermal objective still leads to the thermal cutter")

	SaveManager.cleanup_test_run("batch3_suite")
	print("BATCH3_SUMMARY: passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _check(ok: bool, message: String) -> void:
	if ok:
		_passed += 1
		print("[PASS] ", message)
	else:
		_failed += 1
		printerr("[FAIL] ", message)
