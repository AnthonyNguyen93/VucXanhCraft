extends SceneTree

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


func _snapshot_file(path: String) -> Dictionary:
	var exists := FileAccess.file_exists(path)
	if not exists:
		return {"exists": false, "sha256": "", "size": 0, "bytes": PackedByteArray()}
	return {
		"exists": true,
		"sha256": FileAccess.get_sha256(path),
		"size": FileAccess.get_file_as_bytes(path).size(),
		"bytes": FileAccess.get_file_as_bytes(path),
	}


func _assert_unchanged(label: String, path: String, before: Dictionary) -> void:
	var after := _snapshot_file(path)
	var same := (
		bool(before["exists"]) == bool(after["exists"])
		and String(before["sha256"]) == String(after["sha256"])
		and int(before["size"]) == int(after["size"])
		and (before["bytes"] as PackedByteArray) == (after["bytes"] as PackedByteArray)
	)
	_check(same, "%s (%s unchanged | sha=%s)" % [label, path, String(after["sha256"]).substr(0, 12)])


func _run() -> void:
	var real_save_before := _snapshot_file(SaveManager.DEFAULT_SAVE_PATH)
	var real_bak_before := _snapshot_file(SaveManager.DEFAULT_BACKUP_PATH)

	# 1. Verify configure_test_run isolates away from default paths
	var iso_dir := SaveManager.configure_test_run("iso_verify")
	_check(SaveManager.save_path.begins_with("user://tests/iso_verify/"), "Test save_path redirected under user://tests/iso_verify/ (%s)" % SaveManager.save_path)
	_check(SaveManager.save_path != SaveManager.DEFAULT_SAVE_PATH and SaveManager.backup_path != SaveManager.DEFAULT_BACKUP_PATH, "Configured test paths never alias real player save paths")
	_check(not iso_dir.is_empty(), "configure_test_run returned isolated directory")

	# 2. Real save + backup + load + reload cycle using MainScene inside isolated directory
	var packed := load("res://scenes/main.tscn") as PackedScene
	var main := packed.instantiate() as MainScene
	root.add_child(main)
	await _step(4)
	main.diver.autosave_enabled = false
	main.diver.bag.add_item("quartz_crystal", 3)
	main.diver.chest.add_item("copper_scrap", 5)

	var first_save := main.diver.serialize_all()
	_check(SaveManager.save_state(first_save), "First isolated save writes primary save cleanly")
	main.diver.bag.add_item("copper_scrap", 2)
	var second_save := main.diver.serialize_all()
	_check(SaveManager.save_state(second_save), "Second isolated save rotates primary -> backup cleanly")
	_check(FileAccess.file_exists(SaveManager.save_path) and FileAccess.file_exists(SaveManager.backup_path), "Both isolated primary and backup files created")

	var res_ok := SaveManager.load_state_detailed()
	_check(bool(res_ok.get("ok", false)) and not bool(res_ok.get("used_backup", false)), "load_state_detailed reads primary save cleanly")

	var main2 := packed.instantiate() as MainScene
	root.add_child(main2)
	await _step(4)
	main2.diver.autosave_enabled = false
	main2.diver.deserialize_all(res_ok.get("data", {}))
	_check(main2.diver.bag.count_item("quartz_crystal") == 3 and main2.diver.chest.count_item("copper_scrap") == 5, "Reloaded MainScene preserves exact bag & chest contents in isolated mode")
	main.queue_free()
	main2.queue_free()
	await _step(2)

	_assert_unchanged("After real isolated save/load cycle, real primary save", SaveManager.DEFAULT_SAVE_PATH, real_save_before)
	_assert_unchanged("After real isolated save/load cycle, real backup save", SaveManager.DEFAULT_BACKUP_PATH, real_bak_before)

	# 3. Simulated mid-test failure / abort + delete_save leaves real saves untouched
	SaveManager.configure_test_run("iso_abort_sim")
	SaveManager.save_state(second_save)
	SaveManager.delete_save()
	_assert_unchanged("After SaveManager.delete_save() in test run, real primary save", SaveManager.DEFAULT_SAVE_PATH, real_save_before)
	_assert_unchanged("After SaveManager.delete_save() in test run, real backup save", SaveManager.DEFAULT_BACKUP_PATH, real_bak_before)

	# 4. Corrupt primary save -> recovers from valid backup WITHOUT deleting corrupt primary or backup
	SaveManager.configure_test_run("iso_corrupt")
	var valid_backup := second_save.duplicate(true)
	_check(SaveManager.save_state(valid_backup), "Seeded valid primary save for corruption recovery test")
	_check(SaveManager.save_state(second_save), "Rotated valid save into backup before corrupting primary")
	var f_corrupt := FileAccess.open(SaveManager.save_path, FileAccess.WRITE)
	f_corrupt.store_string("{corrupt primary json!!!")
	f_corrupt.close()

	var rec_res := SaveManager.load_state_detailed()
	_check(bool(rec_res.get("ok", false)) and bool(rec_res.get("used_backup", false)) and bool(rec_res.get("corrupt_primary", false)), "Corrupt primary recovers cleanly from valid .bak.json")
	_check(FileAccess.file_exists(SaveManager.save_path) and FileAccess.file_exists(SaveManager.backup_path), "Corrupt primary and backup files remain preserved on disk during recovery")
	var malformed := second_save.duplicate(true)
	malformed["pos"] = []
	var f_invalid := FileAccess.open(SaveManager.save_path, FileAccess.WRITE)
	f_invalid.store_string(JSON.stringify(malformed))
	f_invalid.close()
	_check(SaveManager.load_state_detailed()["used_backup"], "Structurally invalid position falls back to backup")
	malformed["pos"] = second_save["pos"]
	malformed["version"] = 99
	_check(not SaveManager.save_state(malformed), "Unsupported save version cannot replace existing save")

	# 5. Corrupt BOTH primary + backup -> fails safely, preserves files, and MainScene.continue_saved_game() does NOT start_new_game()
	SaveManager.configure_test_run("iso_corrupt_all")
	for p in [SaveManager.save_path, SaveManager.backup_path]:
		var fw := FileAccess.open(p, FileAccess.WRITE)
		fw.store_string("{completely invalid json!!!")
		fw.close()

	var fail_res := SaveManager.load_state_detailed()
	_check(not bool(fail_res.get("ok", false)) and bool(fail_res.get("corrupt_all", false)) and (fail_res.get("data", {}) as Dictionary).is_empty(), "Corrupt primary+backup reports ok=false, corrupt_all=true")

	var main_err := packed.instantiate() as MainScene
	root.add_child(main_err)
	await _step(4)
	main_err.hud.show_title_screen(SaveManager.has_save())
	main_err.diver.set_paused(true)
	main_err.diver.autosave_enabled = true
	for i in main_err.diver.bag.slots.size():
		main_err.diver.bag.slots[i] = {}
	main_err.continue_saved_game()
	await _step(2)
	_check(main_err.diver.is_paused and not main_err.diver.autosave_enabled and main_err.diver.bag.is_empty_all(), "continue_saved_game() aborts cleanly without starting new game or overwriting corrupt saves")
	_check(FileAccess.file_exists(SaveManager.save_path) and FileAccess.file_exists(SaveManager.backup_path), "All corrupt save files remain untouched on disk after continue_saved_game() failure")
	main_err.start_new_game()
	_check(main_err.diver.autosave_enabled, "An explicit new game re-enables autosave after a load failure")
	main_err.queue_free()
	await _step(2)

	# 6. Clean up all test runs & reset default paths -> re-verify real player saves unchanged
	for run_name in ["iso_verify", "iso_abort_sim", "iso_corrupt", "iso_corrupt_all"]:
		SaveManager.cleanup_test_run(run_name)
	SaveManager.reset_default_paths()

	_assert_unchanged("Final real primary save verification", SaveManager.DEFAULT_SAVE_PATH, real_save_before)
	_assert_unchanged("Final real backup save verification", SaveManager.DEFAULT_BACKUP_PATH, real_bak_before)

	print("SAVE_ISOLATION_SUMMARY: total=%d passed=%d failed=%d skipped=%d" % [_total, _passed, _failures.size(), _skipped])
	if _failures.is_empty():
		print("ALL_SAVE_ISOLATION_TESTS_PASSED (%d/%d)" % [_passed, _total])
		quit(0)
	else:
		printerr("SAVE_ISOLATION_FAILURES: ", _failures)
		quit(1)


func _step(n: int) -> void:
	for _i in n:
		await physics_frame
		await process_frame
