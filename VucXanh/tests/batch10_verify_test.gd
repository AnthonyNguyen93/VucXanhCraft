extends SceneTree

## Batch 10 verify (Nam screenshot 23/12): standing 2 m from the chest
## with an 18.7/20 kg bag, the panel was locked "view only". Root cause:
## saves from before Dot 7 have no starter_chest piece, while the compass
## waypoint hardcoded its spot. Also: real drag-and-drop bag <-> chest.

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


func _slot_of(box: InventoryContainer, item_id: String) -> int:
	for i in box.slots.size():
		if box.slots[i].get("item_id") == item_id:
			return i
	return -1


func _run() -> void:
	SaveManager.configure_test_run("batch10_suite")
	SaveManager.delete_save()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as MainScene
	root.add_child(main)
	main.start_new_game()
	main.hud.dismiss_quest_board()
	var world := main.world
	var diver := main.diver
	diver.autosave_enabled = false
	await physics_frame

	# Reproduce Nam's screenshot: old save (pre-Dot 7) has no starter chest.
	var data := diver.serialize_all()
	var pieces: Array = []
	for pd in data["placed_pieces"]:
		if String(pd.get("uid", "")) != "starter_chest":
			pieces.append(pd)
	data["placed_pieces"] = pieces
	# Bag like the screenshot: 18.7 / 20.0 kg.
	data["bag"] = [
		{"item_id": "stone", "qty": 6},
		{"item_id": "raw_boar", "qty": 6},
		{"item_id": "plant_fiber", "qty": 11},
		{"item_id": "driftwood", "qty": 3},
	]
	diver.deserialize_all(data)
	await physics_frame
	var starter: PlacedPiece = null
	for p in world.placed_pieces:
		if p.uid == "starter_chest":
			starter = p
	_check(starter != null, "Old save migration respawns the starter chest")
	_check(diver.bag.get_total_weight_kg() > 17.0, "Bag nearly full like screenshot (%.1f kg)" % diver.bag.get_total_weight_kg())

	# Stand exactly 2 m away (compass said 2 m in the screenshot).
	diver.global_position = starter.global_position + Vector3(2.0, 0.3, 0.0)
	_check(absf(diver.chest_distance_meters() - 2.0) < 0.05, "Chest distance reads 2.0 m")
	_check(diver.near_station("chest"), "2 m from chest unlocks storage")

	# Open via Tab path (bag tab then chest tab): not locked, drag columns.
	main.hud.craft_panel.open_tab("bag")
	main.hud.craft_panel.open_tab("chest")
	await process_frame
	var texts: Array[String] = []
	_texts(main.hud.craft_panel, texts)
	var joined := "\n".join(texts)
	_check(not joined.contains("Chỉ xem"), "Panel at 2 m is not view-only")
	_check(joined.contains("KÉO") and joined.contains("TÚI ĐỒ") and joined.contains("RƯƠNG ĐỒ"), "Panel explains drag bag -> chest")
	_check(joined.contains("Cất tất cả") and joined.contains("Lấy tất cả"), "Store all / take all kept")

	# Drag Gỗ trôi bag -> chest, then drag it back.
	var panel = main.hud.craft_panel
	var wood_slot := _slot_of(diver.bag, "driftwood")
	var drag_data := {"type": "storage_item", "from_chest": false, "slot_index": wood_slot, "item_id": "driftwood", "qty": 3}
	_check(panel._can_drop_storage(drag_data, true), "Drag from bag can drop on chest column")
	_check(not panel._can_drop_storage(drag_data, false), "Drag from bag cannot drop back on bag column")
	_check(panel._drop_storage(drag_data, true) and diver.chest.count_item("driftwood") == 3, "Dropping on chest stores the whole stack")
	var chest_wood := _slot_of(diver.chest, "driftwood")
	var back_data := {"type": "storage_item", "from_chest": true, "slot_index": chest_wood, "item_id": "driftwood", "qty": 3}
	_check(panel._drop_storage(back_data, false) and diver.bag.count_item("driftwood") == 3, "Dragging back takes the stack to the bag")

	# Click transfer still works, and store all.
	panel._storage_item_clicked(false, _slot_of(diver.bag, "driftwood"))
	_check(diver.chest.count_item("driftwood") == 3, "Click still stores the stack")
	var res := diver.transfer_all("chest", false)
	_check(bool(res["ok"]) and diver.bag.is_empty_all(), "Store all empties the bag")
	main.hud.craft_panel.close_panel()

	# [E] near the chest without aiming at it opens the chest.
	diver.current_target = null
	_check(diver.try_interact_targeted(), "[E] next to chest opens it without exact aim")
	main.hud.craft_panel.close_panel()
	diver.set_modal_open(false)

	# Far away: locked again, with remaining distance in the reason.
	diver.global_position = starter.global_position + Vector3(10.0, 0.3, 0.0)
	_check(not diver.near_station("chest"), "10 m from chest locks storage again")
	_check(diver.station_reason("chest").contains("10.0 m"), "Locked reason shows remaining distance")
	main.hud.craft_panel.open_tab("chest")
	await process_frame
	texts.clear()
	_texts(main.hud.craft_panel, texts)
	joined = "\n".join(texts)
	_check(joined.contains("10.0 m"), "Locked panel shows remaining distance")
	main.hud.craft_panel.close_panel()

	SaveManager.cleanup_test_run("batch10_suite")
	print("BATCH10_SUMMARY: passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("PASS: ", label)
	else:
		_failed += 1
		print("FAIL: ", label)
