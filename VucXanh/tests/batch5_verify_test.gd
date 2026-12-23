extends SceneTree

## Batch 5 verify: signal tower repair + victory + freeplay (120-180 min leg).
## Checks the return leg from the cave, the walk up the west hill to the
## tower, core protection on death (home waters vs priority cache), the
## raft-hold core block, the repair/freeplay objective texts, the corrected
## victory screen, saving immediately on victory, and that the freeplay
## goals named on the victory screen really exist in the game.

var _passed := 0
var _failed := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	SaveManager.configure_test_run("batch5_suite")
	SaveManager.delete_save()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as MainScene
	root.add_child(main)
	main.start_new_game()
	main.hud.dismiss_quest_board()
	var world := main.world
	var diver := main.diver
	var exp := world.expedition
	var hud := main.hud
	diver.autosave_enabled = false
	await physics_frame

	# 1. Tower position and the walk up the west hill from spawn.
	var tower := GameConfig.SIGNAL_TOWER_POS
	_check(is_equal_approx(tower.x, -23.5) and is_equal_approx(tower.z, 1.5), "Signal tower stands on the west hill (-23.5, 1.5)")
	var spawn := Vector2(-15.4, 3.2)
	var tower_xz := Vector2(tower.x, tower.z)
	_check(spawn.distance_to(tower_xz) > 7.0 and spawn.distance_to(tower_xz) < 10.0, "Tower is only ~%.1f m from spawn, a short walk up the hill" % spawn.distance_to(tower_xz))
	var prev_h := world.get_terrain_height(spawn.x, spawn.y)
	var max_step := 0.0
	for i in range(1, 11):
		var p := spawn.lerp(tower_xz, float(i) / 10.0)
		var h := world.get_terrain_height(p.x, p.y)
		max_step = maxf(max_step, absf(h - prev_h))
		prev_h = h
	_check(max_step < 0.6, "West hill path from spawn to tower has no cliff (max 1 m step %.2f m)" % max_step)
	var tower_ground := world.get_terrain_height(tower.x, tower.z)
	_check(tower_ground > 2.0 and tower_ground < 2.6, "Tower ground is ~%.2f m (hilltop, not beach level)" % tower_ground)

	# 2. Return leg: cave -> home island by raft.
	var cave := ExpeditionWorld.SITES["cave"]
	var home := ExpeditionWorld.SITES["home"]
	var leg := cave.distance_to(home)
	_check(leg > 180.0 and leg < 195.0, "Cave to home is %.0f m by raft" % leg)
	_check(leg / 9.7 < 25.0, "Raft covers the cave->home leg in ~%.0f s at full speed" % (leg / 9.7))
	_check(Vector2(9.0, 5.5).distance_to(tower_xz) < 35.0, "Tower is a short walk from the dock (~%.0f m)" % Vector2(9.0, 5.5).distance_to(tower_xz))

	# 3. Core protection on death.
	_check(bool(diver.bag.add_item("signal_core", 1)["ok"]), "Test setup: core added to bag")
	diver.global_position = Vector3(-15.0, 1.0, 3.0)
	diver._drop_recovery_bag()
	_check(diver.bag.count_item("signal_core") == 1, "Core stays in the bag when dying in home waters (quest protected)")
	diver.global_position = Vector3(169.0, 0.0, 45.0)
	diver._drop_recovery_bag()
	_check(diver.bag.count_item("signal_core") == 0, "Core leaves the bag when dying outside home waters")
	_check(diver._pending_core_cache() != null, "Dropped core becomes a priority recovery cache")
	var hud_state: Dictionary = diver.get_hud_state()
	_check(String(hud_state.get("objective_text", "")).contains("Thu hồi Lõi tín hiệu") and String(hud_state.get("objective_target_name", "")) == "Phao Lõi tín hiệu", "HUD points at the core recovery cache after dying with the core")
	# Take the core back from the cache for the repair checks below.
	var cache := diver._pending_core_cache()
	var cache_storage := cache.get_meta("storage") as InventoryContainer
	_check(bool(InventoryContainer.transfer_slot(cache_storage, 0, diver.bag, -1)["ok"]) and diver.bag.count_item("signal_core") == 1, "Core can be recovered from the priority cache into the bag")

	# 4. Raft hold refuses the core.
	exp.set_raft(true)
	diver.global_position = world._dock_raft.position + Vector3(1.0, 0.0, 0.0)
	var core_slot := -1
	for i in diver.bag.slots.size():
		if String(diver.bag.slots[i].get("item_id", "")) == "signal_core":
			core_slot = i
	_check(core_slot >= 0, "Test setup: core found in a bag slot")
	var blocked: Dictionary = diver.transfer_storage("raft", false, core_slot, 1)
	_check(not bool(blocked.get("ok", false)) and String(blocked.get("reason", "")).contains("Giữ Lõi tín hiệu"), "Raft hold refuses the signal core (must stay in the bag)")

	# 5. Repair objective text: return home + core must be in the bag.
	var obj: Dictionary = diver.quest.compute_objective(world.placed_pieces, diver.bag, diver.chest, diver.unlocked_gear)
	_check(String(obj.get("id", "")) == "repair_tower", "Objective is repair_tower while carrying the core")
	_check(String(obj.get("text", "")).contains("đảo chính") and String(obj.get("text", "")).contains("túi"), "Repair objective says to sail home and keep the core in the bag")
	_check(Vector2(obj.get("destination", Vector2.ZERO)).distance_to(tower_xz) < 1.0, "Repair objective compass points at the tower")

	# 6. Tower repair flow + victory screen + immediate save.
	var tower_pos := world.signal_tower.global_position
	diver.global_position = tower_pos + Vector3(2.2, 0.2, 0.0)
	var to_tower := (tower_pos + Vector3(0.0, 1.5, 0.0) - diver.head_pivot.global_position).normalized()
	diver.rotation.y = atan2(-to_tower.x, -to_tower.z)
	diver.pitch = atan2(to_tower.y, Vector2(to_tower.x, to_tower.z).length())
	diver.head_pivot.rotation.x = diver.pitch
	await physics_frame
	await physics_frame
	diver._update_look_ray()
	_check(diver.try_interact_targeted() and diver.quest.signal_repaired and world.signal_tower.tower_repaired and diver.bag.count_item("signal_core") == 0, "Repaired the signal tower with the core from the bag")
	_check(hud._victory_backdrop.visible, "Victory screen shows after repairing the tower")
	var labels: Array[String] = []
	_collect_labels(hud._victory_backdrop, labels)
	var victory_text := "\n".join(labels)
	_check(victory_text.contains("Hang Ngầm") and not victory_text.contains("Tàu đắm"), "Victory screen names the cave as the core source, not the coastal wreck")
	_check(victory_text.contains("cá mập") and victory_text.contains("Titan") and victory_text.contains("Bụi Sim"), "Victory screen lists real freeplay goals (shark, Titan, small islands)")
	var saved: Dictionary = SaveManager.load_state_detailed()
	_check(bool(saved.get("ok", false)) and bool(Dictionary(saved.get("data", {})).get("signal_repaired", false)), "Victory saves immediately (signal_repaired is on disk without waiting for autosave)")

	# 7. Reload: the repaired tower survives a save/load round trip.
	var main2 := (load("res://scenes/main.tscn") as PackedScene).instantiate() as MainScene
	root.add_child(main2)
	await physics_frame
	main2.diver.deserialize_all(Dictionary(saved.get("data", {})))
	_check(main2.diver.quest.signal_repaired and main2.world.signal_tower.tower_repaired, "Reloaded game still has the tower repaired")
	main2.queue_free()

	# 8. Freeplay objective after victory names real goals.
	var free_obj: Dictionary = diver.quest.compute_objective(world.placed_pieces, diver.bag, diver.chest, diver.unlocked_gear)
	_check(String(free_obj.get("id", "")) == "freeplay" and bool(free_obj.get("done", false)), "Objective switches to freeplay after the tower is repaired")
	_check(String(free_obj.get("text", "")).contains("Titan") and String(free_obj.get("text", "")).contains("đảo nhỏ"), "Freeplay objective names Titan and the small islands")

	# 9. The freeplay goals on the victory screen exist in the game.
	_check(GameConfig.RECIPES.has("craft_reef_spear"), "Reef spear (shark hunting) is a real craftable gear")
	_check(GameConfig.RECIPES.has("craft_trim_ballast"), "Trim ballast (Titan craft) is a real craftable gear")
	_check(GameConfig.BUILD_PIECES.has("large_chest") and GameConfig.BUILD_PIECES.has("beacon_lantern"), "Large chest and beacon lantern are real base expansions")
	_check(ExpeditionWorld.SITES.has("north_skerry") and ExpeditionWorld.SITES.has("south_skerry"), "Both small islands (Bui Sim, Bai Da Nam) exist as sites")

	SaveManager.cleanup_test_run("batch5_suite")
	print("BATCH5_SUMMARY: passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _collect_labels(node: Node, out: Array[String]) -> void:
	if node is Label:
		out.append((node as Label).text)
	for child in node.get_children():
		_collect_labels(child, out)


func _check(ok: bool, message: String) -> void:
	if ok:
		_passed += 1
		print("[PASS] ", message)
	else:
		_failed += 1
		printerr("[FAIL] ", message)
