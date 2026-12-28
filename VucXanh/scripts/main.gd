class_name MainScene
extends Node3D

var world: IslandReefWorld
var diver: FirstPersonDiver
var hud: CompactHud


func _ready() -> void:
	world = IslandReefWorld.new()
	world.name = "World"
	add_child(world)

	diver = FirstPersonDiver.new()
	diver.name = "Diver"
	diver.world_ref = world
	diver.global_transform = world.get_spawn_transform()
	add_child(diver)

	hud = CompactHud.new()
	hud.name = "Hud"
	add_child(hud)
	hud.bind_diver(diver)

	var sounds := GameSound.new()
	add_child(sounds)
	diver.sound_cue.connect(sounds.play)
	hud.danger_cue.connect(func(): sounds.play("danger"))

	diver.state_changed.connect(_on_diver_state_changed)
	diver.pause_toggled.connect(func(paused: bool): hud.set_pause_visible(paused))
	diver.modal_requested.connect(func(tab_id: String): hud.open_modal(tab_id))
	diver.status_toast.connect(func(msg: String): hud.show_toast(msg))
	diver.save_requested.connect(_on_save_requested)
	diver.victory_triggered.connect(func(): hud.show_victory_screen(); _on_save_requested(true))
	world.wreck_entrance_reached.connect(func():
		hud.show_toast("Tàu đắm ven bờ · Tìm đường vào qua vòm đá.", 4.5)
	)

	hud.resume_requested.connect(func(): diver.set_paused(false))
	hud.save_requested.connect(func(): _on_save_requested(false))
	hud.new_game_requested.connect(start_new_game)
	hud.continue_game_requested.connect(continue_saved_game)
	hud.quit_requested.connect(func(): get_tree().quit())

	_on_diver_state_changed(diver.get_hud_state())
	if DisplayServer.get_name() != "headless":
		hud.show_title_screen(SaveManager.has_save())


func start_new_game() -> void:
	# Keep the cursor available across both title → board and pause → board.
	hud.show_quest_board()
	diver.set_paused(false)
	hud.hide_title_screen()
	diver.autosave_enabled = true
	diver.reset_session_state()
	world.clear_placed_pieces()
	# Starter chest (Dot 7): ready at the shelter so a full bag can be
	# emptied from minute one; quest camp step then only needs deck+fire.
	world.spawn_placed_piece("chest", Vector3(-12.6, world.get_terrain_height(-12.6, -1.0), -1.0), 35.0, "starter_chest")
	world.legacy_route = false
	world.expedition.reset()
	world.expedition.set_coastal_markers(true, false)
	world.spawn_default_world_items()
	if world.wreck_hatch != null:
		world.wreck_hatch.set_cut_open(false)
	world.reset_route_triggers()
	diver.bag = InventoryContainer.new(GameConfig.BAG_SLOT_COUNT, GameConfig.MAX_BAG_WEIGHT_KG_BASE, false)
	diver.chest = InventoryContainer.new(GameConfig.CHEST_SLOT_COUNT, 9999.0, true)
	diver.survival = SurvivalModel.new()
	diver.quest = QuestModel.new()
	diver.unlocked_gear.clear()
	diver.collected_pickup_uids.clear()
	diver.custom_respawn_uid = ""
	diver.global_transform = world.get_spawn_transform()
	diver.velocity = Vector3.ZERO
	diver.pitch = 0.0
	diver.head_pivot.rotation.x = 0.0
	diver.arm_look_grace()
	diver.sync_dive_state()
	diver.select_empty_hand()
	diver._sync_quest_stage()
	_on_diver_state_changed(diver.get_hud_state())


func continue_saved_game() -> void:
	var res := SaveManager.load_state_detailed()
	if not bool(res.get("ok", false)):
		# Never silently erase or start a new game on corrupt/unreadable save data
		diver.autosave_enabled = false
		hud.show_toast(String(res.get("message", "Không thể đọc file lưu hiện có.")), 6.0)
		return
	var data: Dictionary = res.get("data", {})
	diver.set_paused(true)
	hud.hide_title_screen()
	diver.deserialize_all(data)
	diver.autosave_enabled = true
	var off_shore := world.expedition.piloting and not ExpeditionWorld.in_home_waters(diver.global_position)
	var pause_on_load := diver.is_submerged or off_shore
	if pause_on_load:
		var air := diver.survival
		var description := "Đã tải trên bè ngoài khơi. Bình O2 còn %.0f%%." % (100.0 * air.tank_air_seconds / air.max_tank_air_seconds)
		if diver.is_submerged:
			var seconds := diver.normal_swim_seconds(air.get_total_o2_seconds(), air.depth_meters)
			description = "Đã tải ở %.1f m dưới nước. O2 còn khoảng %.0f giây bơi thường ở độ sâu này." % [air.depth_meters, seconds]
		hud.show_pause_context("%s Chọn Tiếp tục khi sẵn sàng." % description)
	diver.set_paused(pause_on_load)
	if bool(res.get("used_backup", false)):
		hud.show_toast(String(res.get("message", "Đã khôi phục từ bản sao lưu (.bak).")), 5.5)
	elif not pause_on_load:
		hud.show_toast("Đã nạp tiến trình đã lưu.", 3.5)


func _on_save_requested(is_auto: bool) -> void:
	# F5 and the victory autosave can precede the half-second quest tick.
	diver._check_quest_rewards()
	if SaveManager.save_state(diver.serialize_all()):
		if not is_auto:
			hud.show_toast("Đã lưu tiến trình.", 2.5)
	elif not is_auto:
		hud.show_toast("Lỗi khi lưu tiến trình!", 3.0)


func _on_diver_state_changed(st: Dictionary) -> void:
	hud.apply_state(st)
	world.update_atmosphere(bool(st.get("submerged", false)), float(st.get("depth_m", 0.0)), diver.head_pivot.global_position)
