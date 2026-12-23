extends SceneTree

## Batch 8 verify (Nam feedback 23/12): chest storing must be obvious
## (two columns, click to move, store/take all, proximity prompt, correct
## waypoint), footsteps by surface + ambience/chest cues.

var _passed := 0
var _failed := 0


func _init() -> void:
	call_deferred("_run")


func _texts(node: Node, out: Array[String]) -> void:
	if node is Label:
		out.append((node as Label).text)
	elif node is Button:
		out.append((node as Button).text)
	for child in node.get_children():
		_texts(child, out)


func _run() -> void:
	SaveManager.configure_test_run("batch8_suite")
	SaveManager.delete_save()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as MainScene
	root.add_child(main)
	main.start_new_game()
	main.hud.dismiss_quest_board()
	var world := main.world
	var diver := main.diver
	diver.autosave_enabled = false
	await physics_frame

	var starter: PlacedPiece = null
	for p in world.placed_pieces:
		if p.uid == "starter_chest":
			starter = p
	_check(starter != null, "Starter chest exists")
	diver.global_position = starter.global_position + Vector3(1.2, 0.4, 0.0)
	_check(diver.near_station("chest"), "Standing next to starter chest counts as near station")

	# Bag nearly full -> waypoint points at the real starter chest.
	diver.bag.add_item("stone", 10)
	diver.bag.add_item("driftwood", 5)
	diver.bag.add_item("coconut", 2)
	var chest_offset := Vector2.ZERO
	for m in diver._get_waypoints():
		if String(m["name"]) == "Rương đồ (cất đồ)":
			chest_offset = m["offset"]
	var target := Vector2(diver.global_position.x, diver.global_position.z) + chest_offset
	_check(target.distance_to(Vector2(starter.global_position.x, starter.global_position.z)) < 0.6,
		"Chest waypoint points at the starter chest, not the rescue fixture (%s)" % str(target))

	# Panel: two columns, instructions, store/take all buttons.
	main.hud.craft_panel.open_tab("chest")
	await process_frame
	var texts: Array[String] = []
	_texts(main.hud.craft_panel, texts)
	var joined := "\n".join(texts)
	_check(joined.contains("TÚI ĐỒ") and joined.contains("RƯƠNG ĐỒ"), "Chest panel shows Bag and Chest columns")
	_check(joined.contains("KÉO một món"), "Chest panel explains drag-to-move on the panel")
	_check(joined.contains("Cất tất cả") and joined.contains("Lấy tất cả"), "Chest panel has Store all / Take all buttons")
	_check(joined.contains("Cách cất đồ"), "Chest panel detail explains how to store items")

	# Click-transfer equivalent: whole stack bag -> chest, then back.
	var slot := -1
	for i in diver.bag.slots.size():
		if diver.bag.slots[i].get("item_id") == "stone":
			slot = i
	var weight_before := diver.bag.get_total_weight_kg()
	var res := diver.transfer_storage("chest", false, slot, -1)
	_check(bool(res["ok"]) and diver.chest.count_item("stone") == 10, "One transfer stores the whole stack in the chest")
	_check(diver.bag.get_total_weight_kg() < weight_before, "Storing frees bag weight")
	var chest_slot := -1
	for i in diver.chest.slots.size():
		if diver.chest.slots[i].get("item_id") == "stone":
			chest_slot = i
	res = diver.transfer_storage("chest", true, chest_slot, -1)
	_check(bool(res["ok"]) and diver.bag.count_item("stone") == 10, "One transfer takes the stack back to the bag")

	# Store all / take all move everything that fits.
	res = diver.transfer_all("chest", false)
	_check(bool(res["ok"]) and diver.bag.is_empty_all(), "Store all empties the bag into the chest")
	res = diver.transfer_all("chest", true)
	_check(bool(res["ok"]) and diver.bag.count_item("stone") == 10 and diver.bag.count_item("driftwood") == 5,
		"Take all returns the items to the bag")
	main.hud.craft_panel.close_panel()

	# Footstep surface classification matches terrain bands.
	_check(FirstPersonDiver.surface_cue(Vector3(0, 0.6, 0), 0.6, 0.1, false) == "step_sand", "Beach sand footsteps")
	_check(FirstPersonDiver.surface_cue(Vector3(0, 2.0, 0), 2.0, 0.1, false) == "step_grass", "Grass/dirt footsteps inland")
	_check(FirstPersonDiver.surface_cue(Vector3(0, 1.2, 0), 0.6, 0.1, false) == "step_wood", "Deck/raft wood footsteps above terrain")
	_check(FirstPersonDiver.surface_cue(Vector3(0, 1.0, 0), 1.0, 0.9, false) == "step_stone", "Steep rock footsteps")
	_check(FirstPersonDiver.surface_cue(Vector3(0, 0.1, 0), -0.2, 0.1, false) == "step_shallow", "Shallow wading footsteps")
	_check(FirstPersonDiver.surface_cue(Vector3(0, -3.0, 0), -3.0, 0.1, true) == "", "No footsteps while submerged")

	# Sound cues exist and footsteps stay under breathing.
	for cue in ["step_sand", "step_grass", "step_wood", "step_stone", "step_shallow",
			"chest_open", "chest_store", "chest_take", "bird_chirp", "wave_wash", "wind_soft"]:
		_check(GameSound.CUES.has(cue), "Sound cue exists: " + cue)
	_check(float(GameSound.CUES["step_sand"][4]) < float(GameSound.CUES["breath_tired"][4]),
		"Sand footsteps are quieter than tired breathing")

	SaveManager.cleanup_test_run("batch8_suite")
	print("BATCH8_SUMMARY: passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("PASS: ", label)
	else:
		_failed += 1
		print("FAIL: ", label)
