class_name SaveManager
extends RefCounted

## Persistent manual + autosave with configurable paths so tests NEVER touch real player saves.

const DEFAULT_SAVE_PATH := "user://vuc_xanh_v2_save.json"
const DEFAULT_BACKUP_PATH := "user://vuc_xanh_v2_save.bak.json"

static var save_path: String = DEFAULT_SAVE_PATH
static var backup_path: String = DEFAULT_BACKUP_PATH


static func configure_paths(p_save_path: String, p_backup_path: String) -> void:
	save_path = p_save_path
	backup_path = p_backup_path


static func reset_default_paths() -> void:
	save_path = DEFAULT_SAVE_PATH
	backup_path = DEFAULT_BACKUP_PATH


static func configure_test_run(run_id: String) -> String:
	var clean_id := run_id.strip_edges().validate_filename().replace(".", "_")
	if clean_id.is_empty():
		clean_id = "run_%d" % Time.get_ticks_usec()
	var dir_virtual := "user://tests/%s" % clean_id
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_virtual))
	save_path = dir_virtual + "/vuc_xanh_v2_save.json"
	backup_path = dir_virtual + "/vuc_xanh_v2_save.bak.json"
	return dir_virtual


static func cleanup_test_run(run_id: String) -> void:
	var clean_id := run_id.strip_edges().validate_filename().replace(".", "_")
	if clean_id.is_empty():
		reset_default_paths()
		return
	var dir_virtual := "user://tests/%s" % clean_id
	for f_path in [dir_virtual + "/vuc_xanh_v2_save.json", dir_virtual + "/vuc_xanh_v2_save.bak.json"]:
		if FileAccess.file_exists(f_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f_path))
	var abs_dir := ProjectSettings.globalize_path(dir_virtual)
	if DirAccess.dir_exists_absolute(abs_dir):
		DirAccess.remove_absolute(abs_dir)
	reset_default_paths()


static func has_save() -> bool:
	return FileAccess.file_exists(save_path) or FileAccess.file_exists(backup_path)


static func save_state(data: Dictionary) -> bool:
	if not _is_valid_save_dict(data):
		return false
	var txt := JSON.stringify(data, "\t")
	var abs_save := ProjectSettings.globalize_path(save_path)
	if DirAccess.make_dir_recursive_absolute(abs_save.get_base_dir()) != OK:
		return false
	if FileAccess.file_exists(save_path):
		var old_txt := FileAccess.get_file_as_string(save_path)
		var old_parsed = _parse_save(old_txt)
		if _is_valid_save_dict(old_parsed) and not _replace_file(backup_path, old_txt):
			return false
	return _replace_file(save_path, txt)


static func _replace_file(target: String, contents: String) -> bool:
	var temp := target + ".tmp"
	var f := FileAccess.open(temp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(contents)
	f.flush()
	var result := f.get_error()
	f.close()
	var source_path := ProjectSettings.globalize_path(temp)
	if result == OK and DirAccess.rename_absolute(source_path, ProjectSettings.globalize_path(target)) == OK:
		return true
	DirAccess.remove_absolute(source_path)
	return false


static func load_state_detailed() -> Dictionary:
	var primary_exists := FileAccess.file_exists(save_path)
	var backup_exists := FileAccess.file_exists(backup_path)
	if not primary_exists and not backup_exists:
		return {"ok": false, "used_backup": false, "corrupt_primary": false, "corrupt_all": false, "data": {}, "message": "Chưa có dữ liệu lưu."}

	if primary_exists:
		var txt := FileAccess.get_file_as_string(save_path)
		var parsed = _parse_save(txt)
		if _is_valid_save_dict(parsed):
			return {"ok": true, "used_backup": false, "corrupt_primary": false, "corrupt_all": false, "data": parsed as Dictionary, "message": ""}

	if backup_exists:
		var btxt := FileAccess.get_file_as_string(backup_path)
		var bparsed = _parse_save(btxt)
		if _is_valid_save_dict(bparsed):
			return {
				"ok": true,
				"used_backup": true,
				"corrupt_primary": primary_exists,
				"corrupt_all": false,
				"data": bparsed as Dictionary,
				"message": "Bản lưu chính bị hỏng — đã khôi phục từ bản sao lưu dự phòng (.bak).",
			}

	return {
		"ok": false,
		"used_backup": false,
		"corrupt_primary": primary_exists,
		"corrupt_all": true,
		"data": {},
		"message": "Không thể đọc dữ liệu lưu bị hỏng! File lưu hiện có vẫn được giữ nguyên.",
	}


static func load_state() -> Dictionary:
	var res := load_state_detailed()
	return res.get("data", {}) as Dictionary


static func _parse_save(contents: String) -> Variant:
	var parser := JSON.new()
	if parser.parse(contents) != OK:
		return null
	return parser.data


static func _is_valid_save_dict(val: Variant) -> bool:
	if not (val is Dictionary):
		return false
	var d := val as Dictionary
	if d.get("version") != 2 or not _is_position(d.get("pos")):
		return false
	if not _is_inventory(d.get("bag"), GameConfig.BAG_SLOT_COUNT) or not _is_inventory(d.get("chest", []), GameConfig.LARGE_CHEST_SLOT_COUNT):
		return false
	var rewards = d.get("quest_rewards", {})
	if not rewards is Dictionary:
		return false
	for claimed in rewards.values():
		if not claimed is bool:
			return false
	var survival = d.get("survival")
	if not (survival is Dictionary) or not (d.get("unlocked_gear", {}) is Dictionary):
		return false
	for key in ["health", "hunger", "thirst", "tank_air_seconds", "max_tank_air_seconds", "breath_hold_seconds", "max_depth_meters", "simulation_time_seconds", "stamina", "stamina_buff_seconds"]:
		if not _is_number(survival.get(key, 0.0)) or float(survival.get(key, 0.0)) < 0.0:
			return false
	for key in ["yaw", "pitch", "equipped_slot"]:
		if not _is_number(d.get(key, 0.0)):
			return false
	for key in ["torch_lit", "wreck_hatch_cut", "signal_repaired", "expedition_enabled"]:
		if not (d.get(key, false) is bool):
			return false
	if not (survival.get("sprint_exhausted", false) is bool) or not (d.get("custom_respawn_uid", "") is String):
		return false
	var pieces = d.get("placed_pieces", [])
	var collected = d.get("collected_uids", [])
	if not (pieces is Array and collected is Array):
		return false
	for id in collected:
		if not (id is String):
			return false
	for piece in pieces:
		if not (piece is Dictionary) or not (piece.get("piece_id") is String) or not GameConfig.BUILD_PIECES.has(piece["piece_id"]) or not _is_position(piece.get("pos")):
			return false
		if not (piece.get("uid", "") is String):
			return false
		for key in ["yaw", "water_stored", "water_prog"]:
			if not _is_number(piece.get(key, 0.0)):
				return false
	return _is_expedition(d.get("expedition", {}))


static func _is_expedition(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	var data := value as Dictionary
	for key in ["thermal_open", "return_open", "piloting"]:
		if not data.get(key, false) is bool:
			return false
	for key in ["clock", "raft_yaw"]:
		if not _is_number(data.get(key, 0.0)):
			return false
	if not _is_position(data.get("raft_position", [0, 0, 0])) or not _is_inventory(data.get("cargo", []), GameConfig.RAFT_SLOT_COUNT):
		return false
	if not data.get("charts", {}) is Dictionary or not data.get("nodes", {}) is Dictionary:
		return false
	for node in data.get("nodes", {}).values():
		if not node is Array or node.size() != 2 or not _is_number(node[0]) or not _is_number(node[1]):
			return false
	for key in ["explored", "buoys", "caches"]:
		if not data.get(key, []) is Array:
			return false
	for cell in data.get("explored", []):
		if not cell is Array or cell.size() != 2 or not _is_number(cell[0]) or not _is_number(cell[1]):
			return false
	for point in data.get("buoys", []):
		if not _is_position(point):
			return false
	for cache in data.get("caches", []):
		if not cache is Dictionary or not _is_position(cache.get("at")) or not _is_inventory(cache.get("items"), GameConfig.BAG_SLOT_COUNT) or not cache.get("priority", false) is bool:
			return false
	var wildlife = data.get("wildlife", {})
	if not (wildlife is Dictionary):
		return false
	for record in wildlife.values():
		if not (record is Dictionary) or not _is_number(record.get("health")):
			return false
		if not _is_position(record.get("at")) or not _is_number(record.get("rest", 0.0)) or not (record.get("harvested", false) is bool):
			return false
	return true


static func _is_number(value: Variant) -> bool:
	return (value is float or value is int) and is_finite(float(value))


static func _is_position(value: Variant) -> bool:
	return value is Array and value.size() == 3 and _is_number(value[0]) and _is_number(value[1]) and _is_number(value[2])


static func _is_inventory(value: Variant, max_slots: int) -> bool:
	if not (value is Array) or value.size() > max_slots:
		return false
	for entry in value:
		if not (entry is Dictionary):
			return false
		if entry.is_empty():
			continue
		var item = entry.get("item_id")
		var count = entry.get("qty")
		if not (item is String) or not GameConfig.ITEMS.has(item) or not _is_number(count):
			return false
		if float(count) != floor(float(count)) or count <= 0 or count > GameConfig.ITEMS[item]["max_stack"]:
			return false
	return true


static func delete_save() -> void:
	for path in [save_path, backup_path]:
		if path.begins_with("user://tests/") and FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
