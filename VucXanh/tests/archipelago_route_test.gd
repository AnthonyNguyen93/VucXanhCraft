extends SceneTree

## Run a new default campaign with normal physics, collisions, oxygen and costs.
## --fixed-fps 15 speeds up headless rendering. Physics still runs at 60 Hz.
## Coordinates only steer movement and aim. No state is restored or granted.

# -- --base-tank replays the same dive without the optional tank upgrade.
var base_tank := "--base-tank" in OS.get_cmdline_user_args()
var miss_return_vent := "--miss-return-vent" in OS.get_cmdline_user_args()
var suite := "archipelago_route_%d" % OS.get_process_id()
var low_air := INF
var vent_count := 0
var game: MainScene
var d: FirstPersonDiver
var world: IslandReefWorld
var exp: ExpeditionWorld
var note := ""
var passed := 0
var failed := false
var low_hp := INF
var max_depth := 0.0
var max_kg := 0.0
var vent_message := ""


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	SaveManager.configure_test_run(suite)
	SaveManager.delete_save()
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.start_new_game()
	d = game.diver
	world = game.world
	exp = world.expedition
	d.status_toast.connect(_on_toast)
	physics_frame.connect(_sample)
	_key(KEY_ENTER)
	await _ticks(12)
	_check(d.quest.stage_id == "build_camp" and d.unlocked_gear.is_empty(), "new game")
	await _camp()
	await _lagoon()
	await _islands()
	await _freighter()
	await _cave()
	await _tower()
	# Read back the victory autosave only after the real interaction finishes.
	var win := SaveManager.load_state()
	_check(win.get("signal_repaired", false), "victory saved")
	for stage in QuestModel.REWARDS:
		_check(win.get("quest_rewards", {}).get(stage, false), "reward " + stage)
	_check(low_hp > 70.0 and exp.caches.is_empty(), "survived without respawn")
	if failed:
		return
	SaveManager.cleanup_test_run(suite)
	print("ARCHIPELAGO_ROUTE_SUMMARY: passed=%d failed=0 min_hp=%.1f max_depth=%.2f peak_kg=%.1f" % [
		passed, low_hp, max_depth, max_kg])
	quit(0)


func _on_toast(message: String) -> void:
	note = message
	if "Bọt khí O2" in message:
		vent_message = message
		if d.survival.depth_meters > 45.0:
			vent_count += 1


func _sample() -> void:
	low_air = minf(low_air, d.survival.get_total_o2_seconds())
	low_hp = minf(low_hp, d.survival.health)
	max_depth = maxf(max_depth, d.survival.depth_meters)
	max_kg = maxf(max_kg, d.bag.get_total_weight_kg())


func _check(ok: bool, label: String) -> void:
	if failed:
		return
	if ok:
		passed += 1
		return
	failed = true
	printerr("[FAIL] %s at %s | %s | %s" % [label, d.global_position, note, d.current_prompt])
	SaveManager.cleanup_test_run(suite)
	print("ARCHIPELAGO_ROUTE_SUMMARY: passed=%d failed=1" % passed)
	quit(1)


func _log(label: String) -> void:
	var s := d.survival
	print("%.2fs %s | tank %.1f/%.0f + breath %.1f | %.1fm | %.1fkg | HP %.1f | food %.1f water %.1f" % [
		s.simulation_time_seconds, label, s.tank_air_seconds, s.max_tank_air_seconds, s.breath_hold_seconds,
		s.depth_meters, d.bag.get_total_weight_kg(), s.health, s.hunger, s.thirst])


func _camp() -> void:
	for id in ["starter_wood", "starter_stone", "starter_fiber"]:
		await _use(id, "get")
	await _build("foundation", Vector2(-9.6, 4.8))
	await _go(-5, 4)
	for id in ["rb_shore_1", "dw_1", "dw_6", "dw_2", "dw_4"]:
		await _use(id, "get")
	await _go(-13, 9)
	for id in ["st_1", "st_2", "st_3", "st_4"]:
		await _use(id, "get")
	_log("starter haul")
	await _craft("stone_axe")
	await _craft("stone_pick")
	await _use("home_wood_0", "mine")
	await _go(-20, 7)
	await _go(-15, 7)
	await _go(-13.5, 2)
	await _build("campfire", Vector2(-15.6, 3.7))
	await _go(-13.4, 0.9)
	await _store("chest")
	await _go(-15, -2)
	await _use("fb_2", "get")
	await _use("fb_4", "get")
	await _use("home_rock_0", "mine")
	await _go(-14, -2)
	await _store("chest")
	await _go(-16, -2.4)
	await _go(-16, 1)
	await _go(-13, 1.8)
	_log("camp")


func _lagoon() -> void:
	await _pier()
	await _go(20, -3.2, 1.9)
	for id in ["mod_rescue", "cu_rescue_1", "rb_rescue", "cu_rescue_2", "qz_arch_1", "qz_arch_2"]:
		await _use(id, "dive")
	await _rise(110)
	await _use("cu_arch", "dive")
	await _rise(90)
	_log("rescue")
	await _home()
	await _build("workbench", Vector2(-13.5, 4.1))
	await _build("air_pump", Vector2(-11.2, 2.8))
	await _ticks(36)
	await _craft("dive_cutter")
	await _store("chest")
	await _use("air_pump")
	await _pier()
	await _surface(39, -2)
	await _swim(world._wreck.to_global(Vector3(-0.6, 1.5, -5)))
	await _swim(world._wreck.to_global(Vector3(-0.6, 1.55, -3.95)), 0.42)
	await _use("hatch", "cut")
	await _swim(world._wreck.to_global(Vector3(-0.6, 1.55, -1.35)))
	await _use("coastal_wreck_supplies")
	await _use("coastal_wreck_chart")
	_check(exp.charts.has(ExpeditionWorld.COASTAL_CHART), "chart")
	await _swim(world._wreck.to_global(Vector3(-0.6, 1.55, -4.8)))
	await _swim(Vector3(40, -5, 3))
	await _rise(108)
	await _surface(65, 18)
	await _swim(Vector3(65, -5.5, 18))
	await _use("copper_0", "mine")
	await _rise(100)
	await _surface(96, 31)
	await _use("reef_rubber", "dive")
	await _use("outer_reef_rubber", "dive")
	await _rise(260)
	_log("coastal wreck + reef")
	await _home()
	await _store("chest")
	await _go(-18, 1.8)
	await _use("home_palm_0", "mine")
	await _use("fb_1", "get")
	await _go(-20, 7)
	for id in ["home_wood_1", "home_wood_2", "home_wood_3"]:
		await _use(id, "mine")
	await _go(-20, 7)
	await _go(-13.2, 1.7)
	await _craft("raft")
	await _store("chest")
	await _use("air_pump")


func _islands() -> void:
	await _pier(9)
	await _go(9, 4)
	await _use("boat")
	await _sail(Vector2(171, -20))
	await _sail(Vector2(332, -250))
	_key(KEY_E)
	await _go(343, -271)
	await _use("salvage_0", "mine")
	await _use("salvage_1", "mine")
	_check(d.bag.count_item("rubber") == 2, "two crates yield two rubber")
	_log("salvage")
	await _go(357, -281.5)
	await _use("survey_journal", "get")
	await _go(357, -281)
	await _go(343, -271)
	await _go(331.6, -249.5, 2.3)
	await _use("boat")
	await _store("raft")
	await _sail(Vector2(282, -103))
	await _sail(Vector2(260, 190))
	await _sail(Vector2(-46, 419))
	_key(KEY_E)
	await _go(-69, 425)
	await _go(-77, 438)
	await _use("observatory_water", "get")
	_key(KEY_4)
	await _go(-79.1, 440.6)
	await _use("observatory_blueprint", "get")
	_check(exp.charts.has("observatory_blueprint") and exp.charts.has("survey_journal"), "island plans")
	await _go(-79, 440)
	await _go(-69, 425)
	await _go(-50, 422)
	await _board()
	await _sail(Vector2(92, 172))
	await _sail(Vector2(42, 19))
	await _sail(Vector2(9, 5.5))
	await _store("raft", true)
	_key(KEY_E)
	await _home()
	await _store("chest")
	for id in ["dive_fins", "tank_mk2", "cargo_pack", "thermal_cutter"]:
		if id == "tank_mk2" and base_tank:
			continue
		await _craft(id)
	await _use("air_pump")
	_log("upgrades")


func _freighter() -> void:
	await _pier(9.5)
	await _go(9.5, 4)
	await _use("boat")
	await _sail(Vector2(122, 36))
	_key(KEY_E)
	var entry := exp.approach("freighter")
	await _surface(entry.x, entry.y)
	_key(KEY_5)
	_key(KEY_F)
	await _swim(Vector3(entry.x, -33, entry.y))
	await _swim(exp._wreck.to_global(Vector3(0, 2.3, 9.7)), 0.6)
	await _use("thermal", "cut")
	_check(d.torch_lit and d.dive_light.visible, "selecting cutter again keeps shoulder light")
	await _swim(exp._wreck.to_global(Vector3(0, 2.4, 6)))
	_check(d.get_hud_state().objective_target_name == "Bản vẽ áp suất", "inside freighter")
	await _swim(exp._wreck.to_global(Vector3(0, 2.3, -2)))
	await _use("freighter_cell")
	await _use("freighter_parts")
	await _swim(exp._wreck.to_global(Vector3(0, 2.4, -4.9)))
	await _use("pressure_blueprint")
	_check(d.get_hud_state().objective_target_name == "Cửa Bắc", "exit after blueprint")
	await _swim(exp._wreck.to_global(Vector3(0, 2.4, -6.6)), 0.5)
	await _use("exit")
	_check(exp.return_hatch.is_cut, "north latch")
	await _swim(exp._wreck.to_global(Vector3(0, 2.4, -11)))
	await _rise(330)
	_log("north exit")
	await _board()
	await _sail(Vector2(9, 5.5))
	_key(KEY_E)
	await _home()
	await _build("research", Vector2(-15.5, 0.4))
	await _craft("deep_suit")
	await _use("air_pump")
	await _store("chest")
	for id in ["rubber", "plant_fiber"]:
		for slot in d.chest.slots.size():
			if d.chest.slots[slot].get("item_id") == id:
				_check(d.transfer_storage("chest", true, slot, 1).ok, "withdraw " + id)
				break
	await _craft("buoy")
	var budget := "42 giây" if base_tank else "71 giây"
	_check(budget in d.get_hud_state().objective_text, "equipped tank budget")
	_check(exp.deposits.salvage_0.health > 0, "renewable rubber crate has respawned")
	print("Remaining rubber: ", d.chest.count_item("rubber"))


func _cave() -> void:
	await _pier(9.5)
	await _board()
	await _sail(Vector2(151, 46))
	_key(KEY_E)
	_key(KEY_2)
	var entry := exp.approach("cave")
	await _surface(entry.x, entry.y)
	await _swim(Vector3(entry.x, -50, entry.y))
	_key(KEY_G)
	await _ticks(4)
	_check(exp.buoys.size() == 1 and d.bag.count_item("nav_buoy") == 1, "mark cave mouth")
	await _swim(Vector3(160, -50.2, 48))
	_check(d.get_hud_state().objective_target_name == "Lõi tín hiệu", "inside cave")
	await _swim(Vector3(165.8, -51, 47.7))
	_check(vent_count == 1 and "5.5 giây" in vent_message, "cave vent at 51 m")
	_check("chờ" in game.hud._waypoint_label.text, "vent cooldown on compass")
	print(vent_message)
	await _swim(Vector3(175, -52.8, 48.5))
	await _swim(Vector3(182, -54.3, 48.5))
	await _use("deep_signal_core", "dive")
	_log("core")
	# Leave time for reading prompts or getting lost before heading back.
	await _ticks(30 * Engine.physics_ticks_per_second)
	_check(d.get_hud_state().objective_target_name == "Cửa hang phía Tây", "return along tunnel")
	_check(game.hud._alert_panel.visible and "Tây" in game.hud._alert_label.text, "low O2 points west")
	_log("after search delay")
	await _swim(Vector3(175, -52.8, 48.5))
	# Move the return path 2.4 m to the side without disabling the vent.
	var return_z := 50.1 if miss_return_vent else 47.7
	await _swim(Vector3(165.8, -51, return_z))
	await _swim(Vector3(entry.x, -50, entry.y))
	await _rise(440)
	_check(vent_count == (1 if miss_return_vent else 2), "number of cave refills")
	print("Cave refills: ", vent_count)
	_check(not d.is_submerged and low_air > 0, "surface with air")
	print("Minimum total oxygen: %.2f" % low_air)
	_log("out of cave")


func _tower() -> void:
	await _board()
	await _sail(Vector2(9, 5.5))
	_key(KEY_E)
	await _surface(16.7, 0)
	await _go(-6.6, 0)
	await _go(-8, 1.7)
	await _go(-17.6, 2.1)
	await _go(-21, 1.5)
	await _use("signal_tower")
	await _ticks(36)
	_check(d.quest.signal_repaired and world.signal_tower.tower_repaired, "repair tower")
	_check(game.hud._victory_backdrop.visible and d.quest.stage_id == "freeplay", "victory screen")
	_log("victory")


func _pier(x := 13.0) -> void:
	await _go(-8, 1.7)
	await _go(-8.2, 0)
	await _go(x, 0)


func _home() -> void:
	await _surface(17, 0)
	await _go(-6.6, 0)
	await _go(-8, 1.7)
	await _go(-13.2, 1.7)


func _board() -> void:
	var raft := world._dock_raft.position
	await _surface(raft.x, raft.z, 3.2)
	await _use("boat")


func _go(x: float, z: float, stop := 0.55) -> void:
	await _move(Vector3(x, 0, z), stop)


func _surface(x: float, z: float, stop := 0.55) -> void:
	await _move(Vector3(x, 0, z), stop, false, true)


func _swim(at: Vector3, stop := 0.79) -> void:
	await _move(at, stop, true)


func _rise(frames: int) -> void:
	Input.action_press("jump_or_up")
	await _ticks(frames)
	Input.action_release("jump_or_up")
	await _ticks(8)


func _store(id: String, withdraw := false) -> void:
	var result := d.transfer_all(id, withdraw)
	_check(result.ok, "transfer %s %s" % [id, result])
	await _ticks(2)


func _ticks(n: int) -> void:
	for i in n:
		await physics_frame


func _key(k: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = k
	event.pressed = true
	root.push_input(event, true)
	event.pressed = false
	root.push_input(event, true)


func _click(button := MOUSE_BUTTON_LEFT) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.position = root.get_visible_rect().get_center()
	event.pressed = true
	root.push_input(event, true)
	event.pressed = false
	root.push_input(event, true)


func _look(at: Vector3) -> void:
	var dir := at - d.head_pivot.global_position
	var yaw := atan2(-dir.x, -dir.z)
	var pitch := atan2(dir.y, Vector2(dir.x, dir.z).length())
	d._rotate_look(Vector2(wrapf(d.rotation.y - yaw, -PI, PI), d.pitch - pitch) / d.mouse_sensitivity)


func _move(at: Vector3, stop: float, swim := false, surface := false) -> void:
	Input.action_press("move_forward")
	if surface: Input.action_press("jump_or_up")
	var pivot := d.global_position
	for i in 2400:
		if not swim: at.y = d.head_pivot.global_position.y
		if d.head_pivot.global_position.distance_to(at) <= stop: break
		_look(at)
		if i > 0 and i % 45 == 0:
			if d.position.distance_to(pivot) < 0.22: break
			pivot = d.position
		await physics_frame
	Input.action_release("move_forward")
	Input.action_release("jump_or_up")
	await _ticks(12)


func _sail(to: Vector2) -> void:
	_check(exp.piloting, "boarded")
	if not exp.piloting:
		return
	var raft := world._dock_raft
	var pos := raft.position
	for i in 7000:
		var offset := to - Vector2(raft.position.x, raft.position.z)
		var angle := wrapf(atan2(-offset.x, -offset.y) - raft.rotation.y, -PI, PI)
		Input.action_release("move_left")
		Input.action_release("move_right")
		Input.action_release("move_forward")
		if offset.length() < 1.4: break
		if absf(angle) > 0.013:
			Input.action_press("move_left" if angle > 0 else "move_right")
		if absf(angle) < 0.10 and offset.length() > exp._raft_speed * exp._raft_speed / 10.0 + 0.4:
			Input.action_press("move_forward")
		if i > 0 and i % 180 == 0:
			if raft.position.distance_to(pos) < 0.5: break
			pos = raft.position
		await physics_frame
	for key in ["move_left", "move_right", "move_forward"]:
		Input.action_release(key)
	await _ticks(14)
	_check(Vector2(raft.position.x, raft.position.z).distance_to(to) <= 3, "sail to %s" % to)


func _find(id: String) -> Node3D:
	if id == "boat": return exp._raft_marker
	if id == "hatch": return world.wreck_hatch
	if id == "thermal": return exp.thermal_hatch
	if id == "exit": return exp.return_hatch
	if exp.deposits.has(id): return exp.deposits[id]
	for p in world.world_items:
		if p.uid == id: return p
	for piece in world.placed_pieces:
		if piece.piece_id == id: return piece
	for marker in exp.get_children():
		if marker is ExpeditionMarker and marker.marker_id == id: return marker
	return null


func _aim(obj: Node3D) -> bool:
	for h in [0.0, 0.4, 0.8, 1.2, 0.18, -0.18]:
		_look(obj.global_position + Vector3.UP * h)
		d._update_look_ray()
		if d.current_target == obj: return true
	return false


func _use(id: String, verb := "use") -> void:
	var obj := _find(id)
	if obj == null:
		_check(false, "missing " + id)
		return
	match verb:
		"get": await _move(obj.global_position, 1.15)
		"mine": await _move(obj.global_position, 1.85)
		"dive": await _move(obj.global_position + Vector3.UP * 0.85, 1.42, true)
	if not _aim(obj):
		_check(false, "blocked %s at %s by %s" % [id, obj.global_position, d.look_ray.get_collider()])
		return
	if obj is HarvestNode:
		_key(KEY_7 if obj.tool == "axe" else KEY_8)
		for i in obj.max_health:
			if obj.health == 0: break
			_aim(obj)
			_click()
			await _ticks(27)
		_check(obj.health == 0, "mine " + id)
	elif obj is LockedHatch and verb == "cut":
		_key(KEY_5)
		await _ticks(3)
		Input.action_press("interact")
		for i in 150:
			_aim(obj)
			await physics_frame
			if obj.is_cut: break
		Input.action_release("interact")
		_check(obj.is_cut, "cut " + id)
	else:
		_key(KEY_E)
		if obj is PickupItem and obj.interact_kind == "item":
			_check(not obj.is_available(), "collect " + id)
		if id == "boat":
			_check(exp.piloting, "board raft")
	await _ticks(4)


func _build(id: String, at: Vector2) -> void:
	_look(Vector3(at.x, world.get_terrain_height(at.x, at.y), at.y))
	_key(KEY_B)
	for i in GameConfig.BUILD_ORDER.size():
		if d.selected_build_id == id: break
		_click(MOUSE_BUTTON_WHEEL_DOWN)
	await _ticks(3)
	print("BUILD ", d.selected_build_id, " ", d.build_preview_pos, " ", d.build_preview_reason)
	_click()
	_key(KEY_B)
	_check(d.has_station(id), "build " + id)
	await _ticks(2)


func _craft(id: String) -> void:
	var recipe: Dictionary = GameConfig.RECIPES["craft_" + id]
	_key(KEY_TAB)
	var panel := game.hud.craft_panel
	if not panel.visible:
		_check(false, "open panel")
		return
	panel._select_tab(recipe.station)
	for button in panel._list.get_children():
		if button is Button and button.text.ends_with(recipe.name):
			button.pressed.emit()
			break
	for button in panel._detail.get_children():
		if button is Button and button.text == "Chế tạo" and not button.disabled:
			button.pressed.emit()
			break
	note = panel._feedback.text
	panel.close_panel()
	if recipe.kind == "item":
		_check(d.bag.count_item(recipe.out_id) == recipe.out_qty, "craft " + id)
	else:
		_check(d.unlocked_gear.has(recipe.gear_id), "craft " + id)
	await _ticks(6)
