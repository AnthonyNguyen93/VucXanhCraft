extends SceneTree

## Batch 7 verify (Nam feedback 23/12): opening quest board + stage rewards,
## starter chest, rare cargo pack, 42 m pressure gate, O2 waypoints/guide,
## distinct swing kinds, breathing cues in every state.

var _passed := 0
var _failed := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	SaveManager.configure_test_run("batch7_suite")
	SaveManager.delete_save()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as MainScene
	root.add_child(main)
	main.start_new_game()
	var world := main.world
	var diver := main.diver
	diver.autosave_enabled = false
	await physics_frame

	# 3. Quest board text covers route, rewards, O2, depth gate, chest.
	var board := QuestModel.board_text()
	_check(board.contains("BẢNG NHIỆM VỤ") and board.contains("thưởng"), "Quest board names the route and stage rewards")
	_check(board.contains("Bọt khí O2") and board.contains("42 m") and board.contains("Rương đồ"), "Quest board explains O2 sources, 42 m gate and starter chest")
	_check(main.hud._quest_board_backdrop.visible, "Quest board is shown on new game")

	main.hud.dismiss_quest_board()

	# 4. Starter chest exists at the shelter and quest camp skips chest step.
	var starter: PlacedPiece = null
	for p in world.placed_pieces:
		if p.uid == "starter_chest":
			starter = p
	_check(starter != null and starter.piece_id == "chest", "Starter chest is pre-placed on new game")
	_check(diver.near_station("chest") or diver.global_position.distance_to(starter.global_position) < 12.0, "Starter chest is near spawn/shelter")
	var obj: Dictionary = diver.quest.compute_objective(world.placed_pieces, diver.bag, diver.chest, diver.unlocked_gear)
	_check(not String(obj.get("text", "")).contains("rương đồ [B]"), "Camp objective no longer asks to build a chest first")

	# 3b. Completing camp grants the reward once.
	world.spawn_placed_piece("foundation", Vector3(-14, 1, 6), 0, "t_found")
	world.spawn_placed_piece("campfire", Vector3(-13, 1, 6), 0, "t_fire")
	var water_before := diver.bag.count_item("clean_water") + diver.chest.count_item("clean_water")
	diver._check_quest_rewards()
	var water_after := diver.bag.count_item("clean_water") + diver.chest.count_item("clean_water")
	_check(water_after == water_before + 1, "Completing camp grants +1 clean water reward")
	diver._check_quest_rewards()
	_check(diver.bag.count_item("clean_water") + diver.chest.count_item("clean_water") == water_after, "Stage reward is granted only once")

	# 5. Cargo pack is rare: blueprint-gated + hardwood.
	var pack: Dictionary = GameConfig.RECIPES["craft_cargo_pack"]
	_check(String(pack.get("blueprint", "")) == "observatory_blueprint", "Cargo pack needs the South island blueprint")
	_check(int(Dictionary(pack["ingredients"]).get("hardwood", 0)) >= 2, "Cargo pack needs rare hardwood")
	_check(String(pack.get("benefit", "")).contains("hiếm"), "Cargo pack benefit says it is rare and where to get it")

	# 6. Depth gate: warn zone constant, blocked/pushed up past 42 m, suit opens it.
	_check(GameConfig.DEPTH_WARN_METERS < GameConfig.DEPTH_GATE_METERS and is_equal_approx(GameConfig.DEPTH_GATE_METERS, 42.0), "Depth warn 36 m before 42 m gate")
	diver.unlocked_gear.erase("deep_suit")
	diver.global_position = Vector3(166.0, -48.4, 44.0)
	var y_before := diver.global_position.y
	var hp := diver.survival.health
	diver._physics_process(0.1)
	_check(diver.global_position.y > y_before and diver.velocity.y >= 1.6, "Pressure gate pushes the diver back up past 42 m without suit")
	_check(diver.survival.health < hp, "Forcing past the gate still costs pressure health")
	diver.unlocked_gear["deep_suit"] = true
	diver.global_position = Vector3(166.0, -48.4, 44.0)
	hp = diver.survival.health
	diver._physics_process(0.1)
	_check(is_equal_approx(diver.survival.health, hp), "Deep suit opens the deep zone without pressure damage")
	diver.unlocked_gear.erase("deep_suit")

	# 7. O2 waypoint appears when submerged/low; chest waypoint when bag full.
	diver.global_position = Vector3(30.0, -6.0, 0.0)
	diver.is_submerged = true
	diver.survival.tank_air_seconds = 10.0
	var names: Array[String] = []
	for m in diver._get_waypoints():
		names.append(String(m["name"]))
	_check("Bọt khí O2" in names, "Low O2 underwater shows nearest bubble vent waypoint")
	diver.is_submerged = false
	diver.global_position = Vector3(-15.0, 1.0, 3.0)
	diver.bag.add_item("stone", 10)
	diver.bag.add_item("driftwood", 5)
	names.clear()
	for m in diver._get_waypoints():
		names.append(String(m["name"]))
	_check("Rương đồ (cất đồ)" in names, "Near-full bag shows starter chest waypoint (%.1f/%.1f kg, %s)" % [diver.bag.get_total_weight_kg(), diver.bag.max_weight_kg, str(names)])

	# 1. Swing kinds/durations differ per action.
	diver._start_strike("axe")
	var axe_dur := diver.strike_duration
	diver._start_strike("pick")
	_check(diver.strike_kind == "pick" and diver.strike_duration > axe_dur, "Pick swing is slower/heavier than axe swing")
	diver._start_strike("spear")
	_check(diver.strike_kind == "spear" and diver.strike_duration < axe_dur, "Spear thrust is faster than axe chop")
	var st := diver.get_hud_state()
	_check(String(st.get("strike_kind", "")) == "spear" and float(st.get("strike", -1.0)) >= 0.0, "HUD state carries swing kind + phase")

	# 2. Breathing cues exist for calm/swim/tired/gasp/regulator.
	for cue in ["breath_calm", "breath_swim", "breath_tired", "breath_gasp", "regulator", "regulator_quick"]:
		_check(GameSound.CUES.has(cue), "Breathing cue exists: " + cue)

	SaveManager.cleanup_test_run("batch7_suite")
	print("BATCH7_SUMMARY: passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("PASS: ", label)
	else:
		_failed += 1
		print("FAIL: ", label)
