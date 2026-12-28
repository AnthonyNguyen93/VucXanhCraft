class_name FirstPersonDiver
extends CharacterBody3D

## Full First-Person Survival & Base-Building Diver Controller:
## - Free mouse look, smooth walk/sprint/stairs & 3D dive/swim
## - Centered hand & tool poses ([1] Empty, [2/F] Torch, [3] Food, [4] Drink, [5] Cutter, [6/B] Build)
## - RayCast3D interaction, modular shelter building (snap/rotate/cancel/dismantle/relocate)
## - Weight-limited bag, chest transfers, campfire/workbench crafting, manual + autosave.

signal state_changed(state: Dictionary)
signal pause_toggled(paused: bool)
signal modal_requested(tab_id: String)
signal status_toast(msg: String)
signal save_requested(is_auto: bool)
signal restart_requested
signal victory_triggered
signal sound_cue(cue: String)

const WALK_SPEED := 5.5
const SPRINT_SPEED := 8.0
const JUMP_SPEED := 5.2
const GRAVITY := 15.0
const SWIM_SPEED_BASE := 5.6
const FAST_SWIM_BASE := 7.8
const BUILD_REACH_METERS := 6.2
const HARVEST_REACH_METERS := 3.0
const REPEL_REACH_METERS := 2.6
const INTERACT_REACH_METERS := 4.4
const CHEST_REACH_METERS := 3.5
const PICKUP_REACH_METERS := 2.25
const QUICK_FOODS := ["smoked_fish", "roasted_shark", "roasted_venison", "roasted_boar",
	"roasted_octopus", "roasted_squid", "cooked_fish", "roast_coconut", "coconut"]
const FISH_REACH_METERS := 1.95
const LOOK_GRACE_MSEC := 750

var world_ref: IslandReefWorld
var head_pivot: Node3D
var camera: Camera3D
var dive_light: SpotLight3D
var look_ray: RayCast3D
var water_detector: Area3D

var bag: InventoryContainer
var chest: InventoryContainer
var survival: SurvivalModel
var quest: QuestModel
var unlocked_gear: Dictionary = {}
var collected_pickup_uids: Dictionary = {}

var mouse_sensitivity: float = 0.0022
var vm_bob_enabled := true
var custom_respawn_uid := ""
var fast_active := false
var _breathing_timer := 0.0
var _cut_hatch: LockedHatch
var _cut_effect_timer := 0.0
var _cut_active := false
var _cut_requires_release := false
var pitch: float = 0.0
var is_paused: bool = false
var is_modal_open: bool = false
var title_input_locked: bool = false
var is_in_water_body: bool = false
var is_submerged: bool = false

var equipped_slot: int = 0 # 0=empty, 1=torch, 4=cutter, 5=build
var torch_lit: bool = false
var vm_sway: Vector2 = Vector2.ZERO
var vm_bob_phase: float = 0.0
var vm_equip_drop: float = 0.0

# Build mode & relocation state
var build_mode_active: bool = false
var build_cursor_visible := false
var selected_build_id: String = "foundation"
var build_yaw_deg: float = 0.0
var build_preview_pos: Vector3 = Vector3.ZERO
var build_preview_valid: bool = false
var build_preview_reason: String = ""
var _relocate_backup: Dictionary = {} # non-empty when relocating existing piece
var _ghost: PlacedPiece
var _web_pointer_lock: JavaScriptObject
var _had_web_capture := false
var _recover_capture_on_click := false
var _look_drag := false
var _look_grace_until_msec: int = 0
var _catch_cooldown := 0.0
var strike_time := 0.0
var strike_duration := 0.42
var strike_kind := "hand"  # axe/pick/spear/knife/hand: distinct swing arcs (Dot 7)
var _depth_warned := false
var _depth_gate_toast := 0.0
var _o2_guide_toast := 0.0
var _quest_check_timer := 0.0
var _last_quest_stage := "build_camp"
var recovery_cache: ExpeditionMarker
var _sting_push := Vector3.ZERO
var _step_distance := 0.0
var _chest_tutorial_shown := false
var _bag_full_toast_shown := false
var _step_side := 1.0
var _ghost_mat: StandardMaterial3D

var current_target: Node = null
var current_prompt: String = ""
var autosave_enabled: bool = true
var _autosave_timer: float = 0.0


func _ready() -> void:
	add_to_group("diver")
	collision_layer = 2
	collision_mask = 1
	floor_max_angle = deg_to_rad(52.0)
	floor_snap_length = 0.28
	floor_stop_on_slope = true
	safe_margin = 0.015
	max_slides = 6

	bag = InventoryContainer.new(GameConfig.BAG_SLOT_COUNT, GameConfig.MAX_BAG_WEIGHT_KG_BASE, false)
	chest = InventoryContainer.new(GameConfig.CHEST_SLOT_COUNT, 9999.0, true)
	survival = SurvivalModel.new()
	quest = QuestModel.new()

	_ensure_input_actions()
	_build_rig()
	_build_ghost_preview()
	_setup_web_pointer_lock()


func _ensure_input_actions() -> void:
	var bindings := {
		"move_forward": [KEY_W],
		"move_back": [KEY_S],
		"move_left": [KEY_A],
		"move_right": [KEY_D],
		"look_left": [KEY_LEFT],
		"look_right": [KEY_RIGHT],
		"look_up": [KEY_UP],
		"look_down": [KEY_DOWN],
		"capture_mouse": [KEY_P],
		"sprint": [KEY_SHIFT],
		"jump_or_up": [KEY_SPACE],
		"dive_down": [KEY_CTRL, KEY_C],
		"interact": [KEY_E],
		"slot_empty": [KEY_1],
		"slot_torch": [KEY_2],
		"slot_food": [KEY_3],
		"slot_drink": [KEY_4],
		"slot_cutter": [KEY_5],
		"slot_build": [KEY_6, KEY_B],
		"toggle_torch": [KEY_F],
		"toggle_bag": [KEY_TAB, KEY_I],
		"build_rotate": [KEY_R],
		"build_cursor": [KEY_T],
		"build_dismantle": [KEY_X],
		"build_relocate": [KEY_V],
		"quicksave": [KEY_F5],
		"pause_game": [KEY_ESCAPE],
		"slot_axe": [KEY_7], "slot_pick": [KEY_8], "slot_spear": [KEY_9], "slot_knife": [KEY_0],
		"toggle_journal": [KEY_J], "quick_heal": [KEY_H], "drop_bait": [KEY_Q],
		"toggle_map": [KEY_M], "deploy_buoy": [KEY_G], "raft_cargo": [KEY_K], "sleep_shelter": [KEY_N],
	}
	for act in bindings.keys():
		if not InputMap.has_action(act):
			InputMap.add_action(act)
		for k in bindings[act]:
			var ev := InputEventKey.new()
			ev.keycode = k
			if not InputMap.action_has_event(act, ev):
				InputMap.action_add_event(act, ev)


func _build_rig() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.52
	col.shape = cap
	col.position = Vector3(0.0, 0.76, 0.0)
	add_child(col)

	head_pivot = Node3D.new()
	head_pivot.name = "HeadPivot"
	head_pivot.position = Vector3(0.0, 1.40, 0.0)
	add_child(head_pivot)

	camera = Camera3D.new()
	camera.name = "PlayerCamera"
	camera.fov = 72.0
	camera.near = 0.06
	camera.far = 680.0
	head_pivot.add_child(camera)

	look_ray = RayCast3D.new()
	look_ray.name = "LookRay"
	look_ray.target_position = Vector3(0.0, 0.0, -INTERACT_REACH_METERS)
	look_ray.collision_mask = 1 | 8 | ReefFish.HIT_LAYER
	look_ray.collide_with_areas = false
	look_ray.collide_with_bodies = true
	head_pivot.add_child(look_ray)

	dive_light = SpotLight3D.new()
	dive_light.name = "DiveTorchLight"
	dive_light.position = Vector3(0.0, -0.18, -0.32)
	dive_light.look_at_from_position(dive_light.position, Vector3(0.0, -0.02, -12.0), Vector3.UP)
	dive_light.light_color = Color("#FFF4D4")
	dive_light.light_energy = 3.2
	dive_light.spot_range = 26.0
	dive_light.spot_angle = 28.0
	dive_light.spot_attenuation = 0.68
	dive_light.shadow_enabled = false
	dive_light.visible = false
	head_pivot.add_child(dive_light)

	water_detector = Area3D.new()
	water_detector.name = "WaterDetector"
	water_detector.collision_layer = 0
	water_detector.collision_mask = 4
	var wcol := CollisionShape3D.new()
	var wsph := SphereShape3D.new()
	wsph.radius = 0.36
	wcol.shape = wsph
	wcol.position = Vector3(0.0, 0.85, 0.0)
	water_detector.add_child(wcol)
	water_detector.area_entered.connect(func(_a: Area3D): is_in_water_body = true)
	water_detector.area_exited.connect(func(_a: Area3D):
		if water_detector.get_overlapping_areas().is_empty():
			is_in_water_body = false
	)
	add_child(water_detector)


func _build_ghost_preview() -> void:
	_ghost_mat = StandardMaterial3D.new()
	_ghost_mat.albedo_color = Color(0.28, 0.85, 0.72, 0.48)
	_ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ghost_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ghost_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	_ghost = PlacedPiece.new()
	_ghost.name = "BuildGhostPreview"
	_ghost.visible = false
	_ghost.top_level = true
	add_child(_ghost)


func _setup_web_pointer_lock() -> void:
	if not OS.has_feature("web"):
		return
	# Godot's Web backend also calls this method directly. Wrap only our canvas
	# so a rejected browser request never becomes an unhandled promise.
	JavaScriptBridge.eval("""
		window.vucXanhPointerLock = (() => {
			const canvas = document.querySelector('canvas');
			if (!canvas) return null;
			const request = canvas.requestPointerLock?.bind(canvas);
			const frame = window.frameElement;
			const canCapture = window.top === window || (frame &&
				(!frame.hasAttribute('sandbox') || frame.sandbox.contains('allow-pointer-lock')));
			canvas.requestPointerLock = (...args) => {
				if (!canCapture) return;
				try {
					return request?.(...args)?.catch(() => {});
				} catch (error) {
					if (!(error instanceof DOMException)) throw error;
				}
			};
			canvas.addEventListener('contextmenu', event => event.preventDefault());
			canvas.addEventListener('keydown', event => {
				if (event.key === 'F5') event.preventDefault();
			});
			return {
				active: () => document.pointerLockElement === canvas,
				allowed: () => Boolean(canCapture && request)
			};
		})()
	""")
	_web_pointer_lock = JavaScriptBridge.get_interface("vucXanhPointerLock")


func _mouse_captured() -> bool:
	if OS.has_feature("web"):
		return _web_pointer_lock != null and bool(_web_pointer_lock.active())
	return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


func _rotate_look(relative: Vector2) -> void:
	rotation.y -= relative.x * mouse_sensitivity
	pitch = clampf(pitch - relative.y * mouse_sensitivity, deg_to_rad(-82.0), deg_to_rad(82.0))
	head_pivot.rotation.x = pitch
	vm_sway.x = clampf(vm_sway.x - relative.x * 0.28, -16.0, 16.0)
	vm_sway.y = clampf(vm_sway.y - relative.y * 0.22, -14.0, 14.0)


func arm_look_grace() -> void:
	_look_grace_until_msec = Time.get_ticks_msec() + LOOK_GRACE_MSEC


func _look_grace_active() -> bool:
	return Time.get_ticks_msec() < _look_grace_until_msec


func _input(event: InputEvent) -> void:
	if _blocks_gameplay():
		return
	var mouse_looks := _look_drag or (_mouse_captured() and not _look_grace_active())
	if event is InputEventMouseMotion and mouse_looks:
		_rotate_look(event.relative)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and (_look_drag or not _mouse_captured()):
			_look_drag = event.pressed
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_LEFT and event.pressed and _recover_capture_on_click and not _uses_cursor() and not _mouse_captured():
			_sync_mouse_mode()
			_cut_requires_release = true
			get_viewport().set_input_as_handled()


func _blocks_gameplay() -> bool:
	return title_input_locked or is_paused or is_modal_open


func _uses_cursor() -> bool:
	return _blocks_gameplay() or (build_mode_active and build_cursor_visible)


func _unhandled_input(event: InputEvent) -> void:
	if title_input_locked:
		return
	if event.is_action_pressed("quicksave") and not is_modal_open:
		save_requested.emit(false)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pause_game"):
		get_viewport().set_input_as_handled()
		if is_modal_open:
			set_modal_open(false)
			modal_requested.emit("")
		elif build_mode_active:
			cancel_build_mode()
		else:
			set_paused(not is_paused)
		return
	if is_paused:
		return

	if event.is_action_pressed("toggle_bag"):
		set_modal_open(not is_modal_open)
		modal_requested.emit("bag" if is_modal_open else "")
		return

	if is_modal_open:
		return

	if event.is_action_pressed("toggle_journal"):
		_open_panel("journal")
		return
	if event.is_action_pressed("toggle_map") and world_ref != null:
		_open_panel("map")
		return

	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if build_mode_active and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var index := GameConfig.BUILD_ORDER.find(selected_build_id)
			var direction := -1 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1
			select_build_piece(GameConfig.BUILD_ORDER[posmod(index + direction, GameConfig.BUILD_ORDER.size())])
			get_viewport().set_input_as_handled()
			return
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if build_mode_active:
				try_place_selected_building()
			elif equipped_slot == 1:
				toggle_torch()
			elif equipped_slot in [6, 8, 9] and _try_hunt_targeted():
				return
			elif equipped_slot in [6, 7, 9]:
				try_harvest()
			elif equipped_slot == 8 or (equipped_slot == 0 and is_submerged):
				try_catch_fish()

	if event.is_action_pressed("capture_mouse"):
		build_cursor_visible = false
		_sync_mouse_mode()
	elif event.is_action_pressed("build_cursor") and build_mode_active:
		build_cursor_visible = not build_cursor_visible
		_sync_mouse_mode()
		_emit_state()
	elif event.is_action_pressed("slot_empty"):
		select_empty_hand()
	elif event.is_action_pressed("slot_torch"):
		equip_torch(true if equipped_slot != 1 else not torch_lit)
	elif event.is_action_pressed("toggle_torch"):
		toggle_torch()
	elif event.is_action_pressed("slot_food"):
		consume_quick_food()
	elif event.is_action_pressed("slot_drink"):
		consume_quick_drink()
	elif event.is_action_pressed("slot_cutter"):
		select_cutter_tool()
	elif event.is_action_pressed("slot_build"):
		set_build_mode(not build_mode_active)
	elif event.is_action_pressed("slot_axe"):
		select_harvest_tool(6)
	elif event.is_action_pressed("slot_pick"):
		select_harvest_tool(7)
	elif event.is_action_pressed("slot_spear"):
		select_harvest_tool(8)
	elif event.is_action_pressed("slot_knife"):
		select_harvest_tool(9)
	elif event.is_action_pressed("raft_cargo") and near_station("raft"):
		_open_panel("raft")
	elif event.is_action_pressed("deploy_buoy"):
		try_deploy_buoy()
	elif event.is_action_pressed("quick_heal"):
		consume_quick_heal()
	elif event.is_action_pressed("drop_bait"):
		try_drop_bait()
	elif event.is_action_pressed("sleep_shelter"):
		try_sleep()
	elif event.is_action_pressed("interact"):
		try_interact_targeted()
	elif event.is_action_pressed("build_rotate") and build_mode_active:
		rotate_build_preview()
	elif event.is_action_pressed("build_dismantle") and not build_mode_active:
		try_dismantle_targeted()
	elif event.is_action_pressed("build_relocate") and not build_mode_active:
		try_relocate_targeted()



func set_paused(paused: bool) -> void:
	is_paused = paused
	if paused:
		_cut_requires_release = _cut_button_held()
		_cut_active = false
		fast_active = false
	_sync_mouse_mode()
	pause_toggled.emit(paused)


func set_modal_open(open_now: bool) -> void:
	if not open_now and is_instance_valid(recovery_cache):
		var storage := recovery_cache.get_meta("storage") as InventoryContainer
		if storage.is_empty_all():
			world_ref.expedition.caches.erase(recovery_cache)
			recovery_cache.collision_layer = 0
			recovery_cache.queue_free()
		recovery_cache = null
	is_modal_open = open_now
	if open_now:
		_cut_requires_release = _cut_button_held()
		_cut_active = false
		if build_mode_active:
			cancel_build_mode()
	_sync_mouse_mode()


func _sync_mouse_mode() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_look_drag = false
	if _uses_cursor():
		_had_web_capture = false
		_recover_capture_on_click = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif not _mouse_captured():
		_recover_capture_on_click = _web_pointer_lock != null and bool(_web_pointer_lock.allowed())
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _watch_browser_pointer_lock() -> void:
	if _web_pointer_lock == null or _uses_cursor():
		return
	if _mouse_captured():
		_had_web_capture = true
		_recover_capture_on_click = false
	elif _had_web_capture:
		# Browser Esc can be consumed before Godot receives the key.
		_had_web_capture = false
		_recover_capture_on_click = bool(_web_pointer_lock.allowed())


func select_empty_hand() -> void:
	if build_mode_active:
		cancel_build_mode()
	if equipped_slot != 0:
		vm_equip_drop = 1.0
	equipped_slot = 0
	torch_lit = false
	dive_light.visible = false
	_emit_state()


func equip_torch(lit: bool) -> void:
	if build_mode_active:
		cancel_build_mode()
	if equipped_slot != 1:
		vm_equip_drop = 1.0
	equipped_slot = 1
	if torch_lit != lit:
		sound_cue.emit("torch")
	torch_lit = lit
	dive_light.visible = lit
	_emit_state()


func toggle_torch() -> void:
	if equipped_slot in [4, 6, 7, 8, 9]:
		torch_lit = not torch_lit
		dive_light.visible = torch_lit
		sound_cue.emit("torch")
		_emit_state()
	elif equipped_slot != 1:
		equip_torch(true)
	else:
		equip_torch(not torch_lit)


func select_cutter_tool() -> void:
	if not unlocked_gear.has("dive_cutter"):
		status_toast.emit("Chưa có Máy cắt — ghép tại Bàn chế tạo sau khi tìm Mô-đun cắt!")
		return
	if build_mode_active:
		cancel_build_mode()
	if equipped_slot != 4:
		vm_equip_drop = 1.0
	# The cutter supports the same shoulder light as the other diving tools.
	equipped_slot = 4
	_emit_state()


func set_build_mode(active: bool) -> void:
	if not active:
		cancel_build_mode()
		return
	build_mode_active = true
	build_cursor_visible = false
	_sync_mouse_mode()
	equipped_slot = 5
	torch_lit = false
	dive_light.visible = false
	vm_equip_drop = 1.0
	_update_ghost_shape()
	_update_build_preview()
	_emit_state()


func select_build_piece(piece_id: String) -> void:
	if not GameConfig.BUILD_PIECES.has(piece_id) or not _relocate_backup.is_empty():
		return
	selected_build_id = piece_id
	if not build_mode_active:
		set_build_mode(true)
	else:
		_update_ghost_shape()
		_update_build_preview()
		_emit_state()


func rotate_build_preview() -> void:
	build_yaw_deg = fposmod(build_yaw_deg + 90.0, 360.0)
	_update_build_preview()
	_emit_state()


func cancel_build_mode() -> void:
	# If cancelling during a relocation, restore original piece intact!
	if not _relocate_backup.is_empty() and world_ref != null:
		world_ref.spawn_placed_piece(
			String(_relocate_backup["piece_id"]),
			_relocate_backup["pos"],
			float(_relocate_backup["yaw"]),
			String(_relocate_backup["uid"]),
			int(_relocate_backup["water_stored"]),
			float(_relocate_backup["water_prog"])
		)
		_relocate_backup.clear()
		status_toast.emit("Đã hủy di dời — giữ nguyên vị trí cũ.")
	build_mode_active = false
	build_cursor_visible = false
	_sync_mouse_mode()
	if _ghost != null:
		_ghost.visible = false
	if equipped_slot == 5:
		equipped_slot = 0
	_emit_state()


func _update_ghost_shape() -> void:
	_ghost.configure_preview(selected_build_id, _ghost_mat)


func _update_build_preview() -> void:
	if not build_mode_active or world_ref == null:
		_ghost.visible = false
		return
	var cam_fwd := -camera.global_basis.z
	var aim_pt := camera.global_position + cam_fwd * 4.4
	look_ray.force_raycast_update()
	if look_ray.is_colliding():
		aim_pt = look_ray.get_collision_point()
	elif aim_pt.y < 0.0:
		aim_pt.y = world_ref.get_terrain_height(aim_pt.x, aim_pt.z)

	build_preview_pos = world_ref.compute_build_snap(selected_build_id, aim_pt, build_yaw_deg)
	var vcheck := world_ref.validate_build_placement(selected_build_id, build_preview_pos, build_yaw_deg, global_position)
	build_preview_valid = bool(vcheck["ok"])
	build_preview_reason = String(vcheck["reason"])

	if build_preview_valid and _relocate_backup.is_empty():
		var cost: Dictionary = GameConfig.BUILD_PIECES[selected_build_id]["cost"]
		for k in cost.keys():
			var have := InventoryContainer.count_combined(String(k), bag, crafting_storage("build"))
			var need := int(cost[k])
			if have < need:
				build_preview_valid = false
				build_preview_reason = "Thiếu %s (%d/%d)" % [String(GameConfig.ITEMS[k]["name"]), have, need]
				break

	_ghost.position = build_preview_pos
	_ghost.rotation_degrees = Vector3(0.0, build_yaw_deg, 0.0)
	_ghost.visible = true
	_ghost_mat.albedo_color = Color(0.28, 0.85, 0.72, 0.50) if build_preview_valid else Color(0.92, 0.36, 0.34, 0.55)


func try_place_selected_building() -> Dictionary:
	if not build_mode_active or world_ref == null:
		return {"ok": false, "reason": "Không ở chế độ xây."}
	_update_build_preview()
	if not build_preview_valid:
		status_toast.emit(build_preview_reason)
		return {"ok": false, "reason": build_preview_reason}

	# Atomic cost check & deduction ONLY if this is a fresh build (NOT relocation!)
	var is_relocating := not _relocate_backup.is_empty()
	var uid := ""
	var w_stored := 0
	var w_prog := 0.0
	if is_relocating:
		uid = String(_relocate_backup["uid"])
		w_stored = int(_relocate_backup["water_stored"])
		w_prog = float(_relocate_backup["water_prog"])
	else:
		var cost: Dictionary = GameConfig.BUILD_PIECES[selected_build_id]["cost"]
		if not InventoryContainer.consume_combined(cost, bag, crafting_storage("build")):
			status_toast.emit("Không đủ nguyên liệu!")
			return {"ok": false, "reason": "Không đủ nguyên liệu!"}

	var placed := world_ref.spawn_placed_piece(selected_build_id, build_preview_pos, build_yaw_deg, uid, w_stored, w_prog)
	if placed.piece_id == "large_chest":
		chest.expand_to(GameConfig.LARGE_CHEST_SLOT_COUNT)
	_relocate_backup.clear()
	if is_relocating:
		build_mode_active = false
		build_cursor_visible = false
		_ghost.visible = false
		_sync_mouse_mode()
		equipped_slot = 0
		status_toast.emit("Đã dời %s tới vị trí mới." % String(GameConfig.BUILD_PIECES[placed.piece_id]["name"]))
	else:
		status_toast.emit("Đã dựng %s." % String(GameConfig.BUILD_PIECES[placed.piece_id]["name"]))
	sound_cue.emit("build")
	_emit_state()
	return {"ok": true, "piece": placed}


func try_dismantle_targeted() -> Dictionary:
	_update_look_ray()
	if not (current_target is PlacedPiece) or world_ref == null:
		return {"ok": false, "reason": "Hãy nhìn vào mảnh nhà hoặc trạm cần tháo."}
	var p := current_target as PlacedPiece
	if p.uid == "starter_chest":
		var reason := "Rương có sẵn chỉ có thể di dời [V]."
		status_toast.emit(reason)
		return {"ok": false, "reason": reason}
	if p.piece_id in ["chest", "large_chest"] and not chest.is_empty_all():
		var chest_count := 0
		for op in world_ref.placed_pieces:
			if is_instance_valid(op) and op.piece_id in ["chest", "large_chest"]:
				chest_count += 1
		if chest_count <= 1:
			status_toast.emit("Rương vẫn còn đồ — hãy lấy bớt đồ hoặc đặt Rương mới trước!")
			return {"ok": false, "reason": "Rương còn đồ."}

	var refunds: Dictionary = GameConfig.BUILD_PIECES[p.piece_id]["cost"].duplicate()
	if p.water_stored > 0 and p.piece_id in ["fish_trap", "water_collector"]:
		refunds["raw_fish" if p.piece_id == "fish_trap" else "clean_water"] = p.water_stored
	var trial_bag := bag.copy()
	var trial_chest := chest.copy()
	var chest_size := GameConfig.CHEST_SLOT_COUNT
	var other_storage := false
	for piece in world_ref.placed_pieces:
		if piece != p and is_instance_valid(piece) and piece.piece_id in ["chest", "large_chest"]:
			other_storage = true
			if piece.piece_id == "large_chest":
				chest_size = GameConfig.LARGE_CHEST_SLOT_COUNT
	var fallback := other_storage and near_station("chest")
	if chest_size < trial_chest.max_slots:
		var compact := InventoryContainer.new(chest_size, chest.max_weight_kg, true)
		for entry in trial_chest.slots:
			if not entry.is_empty() and not compact.add_item(entry["item_id"], entry["qty"])["ok"]:
				status_toast.emit("Dọn bớt đồ trước khi tháo kho lớn.")
				return {"ok": false, "reason": "Kho còn quá nhiều đồ."}
		trial_chest = compact
	for item_id: String in refunds:
		var amount := int(refunds[item_id])
		if not trial_bag.add_item(item_id, amount)["ok"] and (not fallback or not trial_chest.add_item(item_id, amount)["ok"]):
			status_toast.emit("Túi đầy hoặc quá nặng. Dọn chỗ trước khi tháo.")
			return {"ok": false, "reason": "Túi đầy."}
	var pname := String(GameConfig.BUILD_PIECES[p.piece_id]["name"])
	world_ref.remove_placed_piece(p)
	if custom_respawn_uid == p.uid:
		custom_respawn_uid = ""
	bag.from_array(trial_bag.to_array())
	chest = trial_chest
	status_toast.emit("Đã tháo %s và hoàn lại nguyên liệu." % pname)
	_emit_state()
	return {"ok": true}


func try_relocate_targeted() -> Dictionary:
	_update_look_ray()
	if not (current_target is PlacedPiece) or world_ref == null:
		return {"ok": false, "reason": "Hãy nhìn vào mảnh nhà hoặc trạm cần di dời."}
	var p := current_target as PlacedPiece
	_relocate_backup = {
		"piece_id": p.piece_id,
		"pos": p.global_position,
		"yaw": p.grid_yaw_deg,
		"uid": p.uid,
		"water_stored": p.water_stored,
		"water_prog": p.water_progress,
	}
	selected_build_id = p.piece_id
	build_yaw_deg = p.grid_yaw_deg
	world_ref.remove_placed_piece(p)
	set_build_mode(true)
	status_toast.emit("Đang di dời %s — [Click] đặt mới, [B/Esc] hủy." % String(GameConfig.BUILD_PIECES[selected_build_id]["name"]))
	return {"ok": true}


func try_interact_targeted() -> bool:
	if world_ref != null and world_ref.expedition.piloting:
		world_ref.expedition.leave_raft(self)
		return true
	_update_look_ray()
	if current_target == null:
		# Dot 10: standing by the chest is enough; no exact aim needed.
		return open_chest_panel()

	if current_target is WildlifeAnimal:
		var animal := current_target as WildlifeAnimal
		if not _within_pickup_reach() or animal.health > 0:
			return false
		var meat := animal.collect(bag)
		status_toast.emit("Đã lấy %s. Nướng tại Bếp lửa." % GameConfig.ITEMS[animal.spec["food"]]["name"].to_lower() if meat["ok"] else String(meat["reason"]))
		if meat["ok"]:
			sound_cue.emit("pickup")
			_emit_state()
		return bool(meat["ok"])
	if current_target is ExpeditionMarker:
		var marker := current_target as ExpeditionMarker
		if marker.marker_id in [ExpeditionWorld.COASTAL_SUPPLIES, "recovery"] and not _within_pickup_reach():
			return false
		return _interact_expedition(marker)
	if current_target is PickupItem:
		var item := current_target as PickupItem
		if item.interact_kind == "fixture":
			return _use_starter_fixture(item)
		if item.interact_kind == "spring":
			survival.thirst = minf(GameConfig.MAX_THIRST, survival.thirst + 45.0)
			status_toast.emit("Đã uống nước suối mát (+45% Nước).")
			_emit_state()
			return true
		elif item.interact_kind == "signal_tower":
			if item.tower_repaired:
				status_toast.emit("Trạm phát tín hiệu đang phát sóng ổn định!")
				return true
			if not bag.remove_item("signal_core", 1):
				status_toast.emit("Mang Lõi tín hiệu trong túi để sửa trạm.")
				return false
			item.set_tower_repaired(true)
			quest.signal_repaired = true
			status_toast.emit("Đã khôi phục Trạm phát tín hiệu! Chúc mừng bạn hoàn thành tuyến chính!")
			victory_triggered.emit()
			_emit_state()
			return true
		else:
			if not item.is_available() or not _within_pickup_reach():
				if item.is_available():
					status_toast.emit("Lại gần hơn để nhặt %s." % item.display_name.to_lower())
				return false
			var res := bag.add_item(item.item_id, item.qty)
			if not bool(res["ok"]):
				status_toast.emit(String(res["reason"]))
				return false
			item.mark_collected()
			vm_equip_drop = 0.37
			sound_cue.emit("pickup")
			if item.renewable_respawn_s <= 0.0:
				collected_pickup_uids[item.uid] = true
			status_toast.emit("Đã nhặt +%d %s." % [item.qty, item.display_name])
			_emit_state()
			return true

	if current_target is LockedHatch:
		var hatch := current_target as LockedHatch
		if hatch.is_cut:
			return false
		if hatch.required_gear != "inside":
			if equipped_slot != 4 or not unlocked_gear.has(hatch.required_gear):
				status_toast.emit(hatch.get_prompt_text(unlocked_gear.has(hatch.required_gear), equipped_slot == 4))
			return false
		if not world_ref.expedition.inside_freighter(head_pivot.global_position):
			status_toast.emit("Chốt thoát hiểm chỉ mở từ trong khoang.")
			return false
		hatch.set_cut_open(true)
		_cut_requires_release = true
		status_toast.emit("Đã mở lối thoát phụ về phía Bắc.")
		sound_cue.emit("craft")
		_emit_state()
		return true

	if current_target is PlacedPiece:
		var p := current_target as PlacedPiece
		match p.piece_id:
			"chest", "large_chest":
				if not open_chest_panel():
					status_toast.emit(ExpeditionWorld.HOME_CHEST_REASON)
					return false
				return true
			"campfire":
				set_modal_open(true)
				modal_requested.emit("campfire")
				return true
			"workbench":
				set_modal_open(true)
				modal_requested.emit("workbench")
				return true
			"hammock":
				return _rest_at_hammock(p)
			"research":
				_open_panel("research")
				return true
			"fish_trap":
				if p.water_stored <= 0:
					status_toast.emit("Bẫy chưa có cá. Quay lại sau.")
					return false
				var catch_result := bag.add_item("raw_fish", 1)
				if not catch_result["ok"]:
					status_toast.emit(String(catch_result["reason"]))
					return false
				p.water_stored -= 1
				status_toast.emit("Đã lấy 1 Cá tươi từ bẫy.")
				_emit_state()
				return true
			"water_collector":
				if not p.take_water_bottle():
					status_toast.emit("Bồn đang hứng nước — quay lại sau ít phút.")
					return false
				var add_res := bag.add_item("clean_water", 1)
				if not bool(add_res["ok"]):
					p.water_stored += 1
					status_toast.emit(String(add_res["reason"]))
					return false
				status_toast.emit("Đã lấy +1 Nước sạch từ Bồn hứng nước.")
				_emit_state()
				return true
			"air_pump":
				survival.refill_air_tank()
				status_toast.emit("Đã bơm đầy bình khí O2 (%ds)!" % roundi(survival.max_tank_air_seconds))
				_emit_state()
				return true
	return false


func _use_starter_fixture(fixture: PickupItem) -> bool:
	match fixture.uid:
		"shelter_supplies":
			if not fixture.is_available():
				status_toast.emit("Rương cứu hộ đã trống.")
				return true
			var result := bag.add_item("clean_water", 1)
			if not bool(result["ok"]):
				status_toast.emit(String(result["reason"]))
				return false
			fixture.mark_collected()
			collected_pickup_uids[fixture.uid] = true
			sound_cue.emit("pickup")
			status_toast.emit("Đã lấy 1 Nước sạch. Bấm [4] để uống.")
			_emit_state()
		"shelter_barrel":
			status_toast.emit("Bình đã rò nước. Tìm suối Tây Bắc hoặc dựng Bồn hứng nước [B].")
		"pier_crate":
			status_toast.emit("Thùng rỗng. Xuồng cứu hộ dưới đầm còn mô-đun cắt, đồng và cao su.")
	return true


func try_catch_fish() -> bool:
	if not is_submerged or equipped_slot not in [0, 8] or _catch_cooldown > 0.0:
		return false
	_catch_cooldown = 0.55
	vm_equip_drop = 0.55
	_start_strike("spear" if equipped_slot == 8 else "hand")
	_update_look_ray()
	if not current_target is ReefFish or not _fish_in_reach():
		sound_cue.emit("snap")
		return false
	var result := bag.add_item("raw_fish", 1)
	if not bool(result["ok"]):
		status_toast.emit(String(result["reason"]))
		return false
	(current_target as ReefFish).catch_fish()
	current_target = null
	current_prompt = ""
	sound_cue.emit("pickup")
	status_toast.emit("Đã bắt 1 Cá tươi. Nướng tại Bếp lửa [E].")
	_emit_state()
	return true


func _fish_in_reach() -> bool:
	var reach := 3.7 if equipped_slot == 8 else FISH_REACH_METERS
	return head_pivot.global_position.distance_squared_to(look_ray.get_collision_point()) <= reach * reach


func apply_jelly_sting(away: Vector3) -> void:
	survival.health = maxf(0.0, survival.health - 12.0)
	_sting_push = (away.normalized() + Vector3.UP * 0.20) * 5.5
	sound_cue.emit("sting")
	status_toast.emit("Sứa đốt! Bơi tránh quầng sáng.")


func consume_quick_food() -> Dictionary:
	for fid in QUICK_FOODS:
		for i in bag.slots.size():
			if not bag.slots[i].is_empty() and String(bag.slots[i]["item_id"]) == fid:
				return use_bag_slot(i)
	status_toast.emit("Không còn thức ăn trong túi (hãy nướng Cá ở Bếp lửa hoặc hái Dừa).")
	return {"ok": false}


func consume_quick_drink() -> Dictionary:
	for wid in ["clean_water", "coconut"]:
		for i in bag.slots.size():
			if not bag.slots[i].is_empty() and String(bag.slots[i]["item_id"]) == wid:
				return use_bag_slot(i)
	status_toast.emit("Hết nước uống! Tìm Suối nước ngọt phía Tây Bắc đảo hoặc Dừa/Bồn hứng nước.")
	return {"ok": false}


func use_bag_slot(slot_idx: int) -> Dictionary:
	if slot_idx < 0 or slot_idx >= bag.slots.size() or bag.slots[slot_idx].is_empty():
		return {"ok": false, "reason": "Ô trống."}
	var iid := String(bag.slots[slot_idx]["item_id"])
	var spec: Dictionary = GameConfig.ITEMS.get(iid, {})
	var h_gain := float(spec.get("hunger", 0.0))
	var t_gain := float(spec.get("thirst", 0.0))
	var hp_gain := float(spec.get("health", 0.0))
	var buff := float(spec.get("stamina_buff", 0.0))
	if maxf(maxf(h_gain, t_gain), maxf(hp_gain, buff)) <= 0.0:
		return {"ok": false, "reason": "Món này không dùng trực tiếp được."}
	var useful := (h_gain > 0.0 and survival.hunger < GameConfig.MAX_HUNGER) or (t_gain > 0.0 and survival.thirst < GameConfig.MAX_THIRST)
	useful = useful or (hp_gain > 0.0 and survival.health < GameConfig.MAX_HEALTH) or (buff > survival.stamina_buff_seconds)
	if not useful:
		return {"ok": false, "reason": "Chưa cần dùng món này."}
	bag.remove_at(slot_idx, 1)
	if h_gain > 0.0:
		survival.hunger = minf(GameConfig.MAX_HUNGER, survival.hunger + h_gain)
	if t_gain > 0.0:
		survival.thirst = minf(GameConfig.MAX_THIRST, survival.thirst + t_gain)
	survival.health = minf(GameConfig.MAX_HEALTH, survival.health + hp_gain)
	survival.stamina_buff_seconds = maxf(survival.stamina_buff_seconds, buff)
	status_toast.emit("Đã dùng %s." % String(spec["name"]))
	_emit_state()
	return {"ok": true}


func craft_recipe(recipe_id: String, context_station: String = "") -> Dictionary:
	if not GameConfig.RECIPES.has(recipe_id):
		return {"ok": false, "reason": "Công thức không tồn tại."}
	var rec: Dictionary = GameConfig.RECIPES[recipe_id]
	var lock := recipe_lock_reason(rec, context_station)
	if not lock.is_empty():
		return {"ok": false, "reason": lock}
	if String(rec["kind"]) == "gear" and unlocked_gear.has(rec["gear_id"]):
		return {"ok": false, "reason": "Đã sở hữu trang bị này."}
	var station := _recipe_station(rec, context_station)
	var storage := crafting_storage(station)
	var trial_bag := bag.copy()
	var trial_chest := storage.copy() if storage else null
	if not InventoryContainer.consume_combined(rec["ingredients"], trial_bag, trial_chest):
		return {"ok": false, "reason": "Thiếu nguyên liệu!"}
	if String(rec["kind"]) == "item":
		var result := trial_bag.add_item(rec["out_id"], rec["out_qty"])
		if not result["ok"]:
			return result
	bag.from_array(trial_bag.to_array())
	if storage != null:
		storage.from_array(trial_chest.to_array())
	if String(rec["kind"]) == "gear":
		var gid := String(rec["gear_id"])
		unlocked_gear[gid] = true
		_apply_gear_upgrades(gid == "tank_o2_mk2")
		if gid == "sail_raft":
			world_ref.expedition.set_raft(true)
	sound_cue.emit("cook" if station == "campfire" else "craft")
	status_toast.emit("Đã chế tạo %s!" % String(rec["name"]))
	_emit_state()
	return {"ok": true}


func has_station(station_id: String) -> bool:
	if world_ref == null:
		return false
	for piece in world_ref.placed_pieces:
		if is_instance_valid(piece) and (piece.piece_id == station_id or (station_id == "chest" and piece.piece_id == "large_chest")):
			return true
	return false


func _apply_gear_upgrades(new_tank: bool = false) -> void:
	bag.max_weight_kg = GameConfig.MAX_BAG_WEIGHT_KG_UPGRADED if unlocked_gear.has("cargo_pack") else GameConfig.MAX_BAG_WEIGHT_KG_BASE
	var tank_capacity := GameConfig.TANK_AIR_MK2_SECONDS if unlocked_gear.has("tank_o2_mk2") else GameConfig.TANK_AIR_BASE_SECONDS
	survival.set_tank_capacity(tank_capacity, new_tank)
	if dive_light != null:
		dive_light.light_energy = 4.5 if unlocked_gear.has("dive_torch_mk2") else 3.2
		dive_light.spot_range = 36.0 if unlocked_gear.has("dive_torch_mk2") else 26.0


func _physics_process(delta: float) -> void:
	if is_paused or is_modal_open or title_input_locked:
		return

	_watch_browser_pointer_lock()
	if not _mouse_captured() and not _look_grace_active():
		var look := Input.get_vector("look_left", "look_right", "look_up", "look_down")
		if look != Vector2.ZERO:
			_rotate_look(look * 830.0 * delta)

	_catch_cooldown = maxf(0.0, _catch_cooldown - delta)
	strike_time = maxf(0.0, strike_time - delta)
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var sprint_held := Input.is_action_pressed("sprint")
	var in_water := is_in_water_body or global_position.y < (GameConfig.WATER_SURFACE_Y - 0.25)
	var on_raft := world_ref != null and world_ref.expedition.piloting
	var vertical_input := in_water and (Input.is_action_pressed("jump_or_up") != Input.is_action_pressed("dive_down"))
	var fast := sprint_held and survival.can_sprint() and (input_vec.length_squared() > 0.001 or vertical_input) and not on_raft
	if on_raft:
		world_ref.expedition.sail(delta, input_vec, self)
		in_water = false
	else:
		if in_water:
			_process_swim(delta, input_vec, fast)
		else:
			_process_walk(delta, input_vec, fast)
		velocity += _sting_push * minf(delta * 8.0, 1.0)
		_sting_push = _sting_push.move_toward(Vector3.ZERO, 15.0 * delta)
		move_and_slide()
		var edge := GameConfig.WORLD_EDGE - 1.0
		global_position.x = clampf(global_position.x, -edge, edge)
		global_position.z = clampf(global_position.z, -edge, edge)
	var real_velocity := get_real_velocity()
	var movement_speed := real_velocity.length() if in_water else Vector2(real_velocity.x, real_velocity.z).length()
	fast_active = fast and movement_speed > 0.35
	survival.step_stamina(delta, sprint_held, fast_active)
	var speed_horiz := Vector2(velocity.x, velocity.z).length()
	if speed_horiz > 0.35:
		vm_bob_phase += delta * (6.2 if not in_water else 4.2)
	var bob := sin(vm_bob_phase * 2.0) * (0.018 if in_water else 0.036)
	camera.position.y = lerpf(camera.position.y, bob if vm_bob_enabled and speed_horiz > 0.35 else 0.0, minf(delta * 10.0, 1.0))
	_step_sound(in_water, speed_horiz, delta)

	var eye_y := head_pivot.global_position.y
	var was_submerged := is_submerged
	is_submerged = eye_y < (GameConfig.WATER_SURFACE_Y - 0.04)
	if is_submerged != was_submerged:
		sound_cue.emit("splash" if is_submerged else "surface")
	var depth_m := maxf(0.0, GameConfig.WATER_SURFACE_Y - eye_y) if is_submerged else 0.0
	var drink_n := bag.count_item("clean_water") + bag.count_item("coconut")
	survival.step(delta, is_submerged, depth_m, drink_n, _air_multiplier(), not in_water and not on_raft)
	_step_breathing(delta)
	_depth_gate_toast = maxf(0.0, _depth_gate_toast - delta)
	_o2_guide_toast = maxf(0.0, _o2_guide_toast - delta)
	if depth_m < 30.0:
		_depth_warned = false
	if not unlocked_gear.has("deep_suit"):
		if depth_m > GameConfig.DEPTH_WARN_METERS and depth_m <= GameConfig.DEPTH_GATE_METERS and not _depth_warned:
			_depth_warned = true
			status_toast.emit("Áp suất tăng mạnh — vùng sâu quá 42 m bị chặn. Cần Đồ chịu áp suất sâu (bản vẽ trong Tàu Hàng) mới xuống tiếp được.")
			sound_cue.emit("danger")
		if depth_m > GameConfig.DEPTH_GATE_METERS:
			# Pressure gate: damage + buoyant push back above 42 m, so the
			# player cannot simply keep descending forever (Dot 7).
			survival.health = maxf(0.0, survival.health - (4.0 + (depth_m - GameConfig.DEPTH_GATE_METERS) * 0.24) * delta)
			var excess := depth_m - GameConfig.DEPTH_GATE_METERS
			global_position.y += minf(excess, 2.2 * delta + 0.02)
			velocity.y = maxf(velocity.y, 1.6)
			if _depth_gate_toast <= 0.0:
				_depth_gate_toast = 4.0
				status_toast.emit("Bị áp suất chặn ở 42 m! Trồi lên — chế Đồ chịu áp suất sâu rồi mới xuống Hang Ngầm (~55 m).")
				sound_cue.emit("danger")
	if is_submerged and survival.get_total_o2_seconds() < survival.get_max_total_o2_seconds() * 0.30 and _o2_guide_toast <= 0.0:
		_o2_guide_toast = 12.0
		if _under_cave_roof():
			status_toast.emit("O2 thấp! Bơi về Tây đến cửa hang trước khi trồi lên.")
		else:
			status_toast.emit("O2 thấp! Ra khỏi khoang rồi trồi lên [Space] hoặc tìm cột bọt khí.")
	_quest_check_timer -= delta
	if _quest_check_timer <= 0.0:
		_quest_check_timer = 0.5
		_check_quest_rewards()
		var bag_ratio := bag.get_total_weight_kg() / maxf(bag.max_weight_kg, 0.01)
		if bag_ratio >= 0.85 and not _bag_full_toast_shown and not is_submerged:
			_bag_full_toast_shown = true
			status_toast.emit("Túi sắp đầy! Đi theo mốc 'Rương đồ (cất đồ)' trên la bàn về chòi, tới gần rương bấm [E], rồi bấm món trong túi để cất sang rương.")
		elif bag_ratio < 0.65:
			_bag_full_toast_shown = false
	if survival.health <= 0.0:
		_respawn_at_beach()

	if world_ref != null:
		world_ref.step_world_simulation(delta, self)

	_update_look_ray()
	_step_cutting(delta, _cut_button_held())
	if build_mode_active:
		_update_build_preview()

	vm_sway = vm_sway.lerp(Vector2.ZERO, clampf(delta * 9.0, 0.0, 1.0))
	vm_equip_drop = lerpf(vm_equip_drop, 0.0, clampf(delta * 10.0, 0.0, 1.0))

	if autosave_enabled and DisplayServer.get_name() != "headless":
		_autosave_timer += delta
		if _autosave_timer >= GameConfig.AUTOSAVE_INTERVAL_SECONDS:
			_autosave_timer = 0.0
			save_requested.emit(true)

	_emit_state()


# Surface under the feet (Dot 8): matches _terrain_color bands so what the
# player sees is what they hear. Static + pure for headless tests.
static func surface_cue(pos: Vector3, ground_y: float, slope: float, submerged: bool) -> String:
	if submerged:
		return ""
	if ground_y < 0.12 and pos.y < 0.35:
		return "step_shallow"
	if pos.y > ground_y + 0.15:
		return "step_wood"
	if slope > 0.55:
		return "step_stone"
	if ground_y >= 1.38:
		return "step_grass"
	return "step_sand"


func _step_sound(in_water: bool, speed: float, delta: float) -> void:
	# Shallow wading still steps (splashy), deep swimming does not.
	var ground := world_ref.get_terrain_height(global_position.x, global_position.z) if world_ref != null else 0.0
	var wading := in_water and not is_submerged and ground > -0.75
	if (in_water and not wading) or not is_on_floor() or speed < 0.7 or world_ref == null:
		_step_distance = 0.0
		return
	_step_distance += speed * delta
	var stride := 2.05 if speed > 6.5 else 1.55
	if _step_distance >= stride:
		_step_distance = 0.0
		_step_side = -_step_side
		var slope := maxf(
			absf(world_ref.get_terrain_height(global_position.x + 0.8, global_position.z) - ground),
			absf(world_ref.get_terrain_height(global_position.x, global_position.z + 0.8) - ground)) / 0.8
		var cue := surface_cue(global_position, ground, slope, is_submerged)
		if not cue.is_empty():
			sound_cue.emit(cue)


func _process_walk(delta: float, input_vec: Vector2, fast: bool) -> void:
	var spd := SPRINT_SPEED if fast else WALK_SPEED
	var wish_dir := (global_basis * Vector3(input_vec.x, 0.0, input_vec.y)).normalized()
	velocity.x = lerpf(velocity.x, wish_dir.x * spd, clampf(delta * 12.0, 0.0, 1.0))
	velocity.z = lerpf(velocity.z, wish_dir.z * spd, clampf(delta * 12.0, 0.0, 1.0))
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	elif Input.is_action_just_pressed("jump_or_up"):
		velocity.y = JUMP_SPEED


func _process_swim(delta: float, input_vec: Vector2, fast: bool) -> void:
	var swim_s := (SWIM_SPEED_BASE * 1.28) if unlocked_gear.has("dive_fins") else SWIM_SPEED_BASE
	if survival.is_well_fed():
		swim_s *= GameConfig.WELL_FED_SWIM_MULTIPLIER
	var fast_s := (FAST_SWIM_BASE * 1.22) if unlocked_gear.has("dive_fins") else FAST_SWIM_BASE
	var spd := fast_s if fast else swim_s
	var cam_basis := camera.global_basis
	var wish := (-cam_basis.z * (-input_vec.y) + cam_basis.x * input_vec.x)
	if Input.is_action_pressed("jump_or_up"):
		wish.y += 0.85
	if Input.is_action_pressed("dive_down"):
		wish.y -= 0.85
	if wish.length_squared() > 0.001:
		wish = wish.normalized()
	velocity = velocity.lerp(wish * spd, clampf(delta * 6.5, 0.0, 1.0))
	if global_position.y > GameConfig.WATER_SURFACE_Y - 0.65 and velocity.y > 0.0 and not Input.is_action_pressed("jump_or_up"):
		velocity.y *= 0.4


func _update_look_ray() -> void:
	var previous := current_target
	current_target = null
	current_prompt = ""
	if look_ray == null:
		return
	look_ray.force_raycast_update()
	var col := look_ray.get_collider() if not build_mode_active and look_ray.is_colliding() else null
	if col is StaticBody3D and world_ref != null and near_station("raft") and head_pivot.global_position.y >= -0.5:
		var boarding := world_ref.expedition.boarding_target(col)
		if boarding != null:
			col = boarding
	if is_instance_valid(previous) and previous is PickupItem and previous != col:
		previous.set_targeted(false)
	if col is PickupItem:
		current_target = col
		var reachable: bool = col.interact_kind != "item" or _within_pickup_reach()
		col.set_targeted(reachable)
		current_prompt = col.get_prompt_text() if reachable else "Lại gần hơn · " + col.display_name
	elif col is WildlifeAnimal:
		current_target = col
		var animal := col as WildlifeAnimal
		current_prompt = ("Lại gần để lấy thịt · " + String(animal.spec["name"])) if animal.health == 0 and not _within_pickup_reach() else animal.prompt()
		if animal.health > 0:
			var reason := _hunt_blocker(animal)
			current_prompt += " · " + (reason if reason != "" else "[Click] Săn")
	elif col is ReefFish and equipped_slot in [0, 8] and is_submerged:
		current_target = col
		current_prompt = ("[Click] Lao cá" if equipped_slot == 8 else "[Chuột trái] Vồ cá") if _fish_in_reach() else "Bơi gần hơn để bắt cá"
	elif col is HarvestNode:
		current_target = col
		var node := col as HarvestNode
		if not _within_reach(HARVEST_REACH_METERS):
			current_prompt = "Lại gần hơn để khai thác · %s" % node.display_name
		else:
			current_prompt = "%s · %d/%d · %s" % [node.display_name, node.health, node.max_health, "[Click] Khai thác" if _harvest_power(node) > 0 else "Cần " + node.required_tool()]
	elif col is ExpeditionMarker:
		current_target = col
		var marker := col as ExpeditionMarker
		current_prompt = marker.prompt
		if world_ref.expedition.charts.has(marker.marker_id):
			current_prompt = "Đã ghi lại · [J] Xem Nhật ký"
		if marker.marker_id == "pier_mooring_post" and not world_ref.expedition.can_recall_raft():
			current_prompt = "Cọc neo · Dùng khi bè ở cách bến hơn 18 m"
		if marker.marker_id in [ExpeditionWorld.COASTAL_SUPPLIES, "recovery"] and not _within_pickup_reach():
			current_prompt = "Lại gần để lấy vật tư"
		if marker.marker_id == "predator":
			current_prompt = "Cá săn mồi · Trang bị dao lặn [0]"
			if equipped_slot == 9:
				current_prompt = "Cá săn mồi · " + ("[Click] Xua" if _within_reach(REPEL_REACH_METERS) else "Bơi gần hơn để xua")
	elif col is PlacedPiece:
		current_target = col
		current_prompt = (col as PlacedPiece).get_prompt_text()
	elif col is LockedHatch:
		current_target = col
		var hatch := col as LockedHatch
		current_prompt = hatch.get_prompt_text(unlocked_gear.has(hatch.required_gear), equipped_slot == 4)
	# Dot 8: standing next to the chest is enough to learn the key, even
	# without aiming the look ray exactly at it.
	if current_prompt.is_empty() and near_station("chest"):
		current_prompt = "[E] Mở Rương đồ — kéo đồ từ túi sang rương để cất"


func _within_pickup_reach() -> bool:
	return _within_reach(PICKUP_REACH_METERS)


func _within_reach(meters: float) -> bool:
	return head_pivot.global_position.distance_squared_to(look_ray.get_collision_point()) <= meters * meters


func _respawn_at_beach() -> void:
	if world_ref != null:
		if not world_ref.legacy_route:
			_drop_recovery_bag()
		world_ref.expedition.piloting = false
		global_transform = world_ref.get_spawn_transform()
		var hammock := _find_respawn_hammock()
		if hammock:
			global_position = hammock.to_global(Vector3(0.0, 0.14, 0.72))
	velocity = Vector3.ZERO
	survival.health = 70.0
	survival.hunger = maxf(survival.hunger, 45.0)
	survival.thirst = maxf(survival.thirst, 45.0)
	survival.breath_hold_seconds = GameConfig.BREATH_HOLD_MAX_SECONDS
	if not has_station("air_pump"):
		survival.tank_air_seconds = clampf(maxf(60.0, survival.tank_air_seconds), 0.0, survival.max_tank_air_seconds)
	survival.stamina = GameConfig.MAX_STAMINA
	survival.sprint_exhausted = false
	fast_active = false
	sync_dive_state()
	var dropped := world_ref != null and not world_ref.legacy_route and not world_ref.expedition.caches.is_empty()
	status_toast.emit("Đã hồi sinh. Xem dấu đồ thu hồi [M], nạp khí rồi quay lại." if dropped else "Đã hồi sinh. Hãy nghỉ ngơi và nạp khí/nước.")


func get_hud_state() -> Dictionary:
	var fwd := -global_basis.z
	var yaw_deg := fposmod(rad_to_deg(atan2(fwd.x, -fwd.z)), 360.0)
	var placed_list: Array = world_ref.placed_pieces if world_ref != null else []
	var obj := quest.compute_objective(placed_list, bag, chest, unlocked_gear)
	if world_ref != null and not world_ref.legacy_route:
		var core_cache := _pending_core_cache()
		if core_cache and not quest.signal_repaired:
			obj = {"text": "Thu hồi Lõi tín hiệu rồi trở về đảo chính an toàn.", "target": "Phao Lõi tín hiệu", "destination": Vector2(core_cache.position.x, core_cache.position.z)}
		elif obj["id"] == "repair_tower" and _under_cave_roof():
			obj = {"text": "Đã lấy lõi. Bơi về Tây dọc lối cũ ở độ sâu 50–55 m. Qua cửa hang mới trồi lên [Space].", "target": "Cửa hang phía Tây", "destination": ExpeditionWorld.CAVE_ENTRY}
		elif obj["id"] in ["claim_core", "cut_wreck_hatch"]:
			obj = _expedition_objective()
		elif obj["id"] == "build_camp" and (not unlocked_gear.has("stone_axe") or not unlocked_gear.has("stone_pick")):
			obj["text"] += "\n[Tab] Ghép Rìu đá [7] và Cuốc đá [8] từ gỗ, đá trên bãi."
	var objective_offset := Vector2.ZERO
	if obj.has("destination"):
		objective_offset = obj["destination"] - Vector2(global_position.x, global_position.z)
	return {
		"equipped_slot": equipped_slot,
		"torch_lit": torch_lit,
		"submerged": survival.submerged,
		"depth_m": survival.depth_meters,
		"o2_seconds": survival.get_total_o2_seconds(),
		"air_multiplier": _air_multiplier(),
		"stamina_pct": survival.stamina,
		"well_fed": survival.is_well_fed(),
		"stamina_buff_seconds": survival.stamina_buff_seconds,
		"max_o2_seconds": survival.get_max_total_o2_seconds(),
		"tank_seconds": survival.tank_air_seconds,
		"max_tank_seconds": survival.max_tank_air_seconds,
		"has_air_pump": has_station("air_pump"),
		"in_cave": _under_cave_roof(),
		"pressure_risk": survival.depth_meters > 42.0 and not unlocked_gear.has("deep_suit"),
		"tool_icon": _tool_icon(),
		"forged_tool": (equipped_slot == 6 and unlocked_gear.has("iron_axe")) or (equipped_slot == 7 and unlocked_gear.has("alloy_pick")),
		"tool_gear": unlocked_gear,
		"strike": clampf(1.0 - strike_time / maxf(strike_duration, 0.01), 0.0, 1.0) if strike_time > 0.0 else 0.0,
		"strike_kind": strike_kind,
		"depth_gate_m": GameConfig.DEPTH_GATE_METERS,
		"has_deep_suit": unlocked_gear.has("deep_suit"),
		"cut_fraction": _cut_hatch.cut_progress / LockedHatch.CUT_SECONDS if is_instance_valid(_cut_hatch) and current_target == _cut_hatch else 0.0,
		"cut_active": _cut_active,
		"piloting": world_ref != null and world_ref.expedition.piloting,
		"health_pct": survival.health,
		"hunger_pct": survival.hunger,
		"thirst_pct": survival.thirst,
		"bag_weight": bag.get_total_weight_kg(),
		"bag_max_weight": bag.max_weight_kg,
		"food_count": _quick_food_count(),
		"food_icon": _quick_food_icon(),
		"drink_count": bag.count_item("clean_water") + bag.count_item("coconut"),
		"has_cutter": unlocked_gear.has("dive_cutter"),
		"low_water_guide": survival.low_water_guide_active,
		"objective_text": String(obj["text"]),
		"objective_offset": objective_offset,
		"objective_target_name": String(obj.get("target", "")),
		"waypoints": _get_waypoints(),
		"prompt_text": current_prompt,
		"build_active": build_mode_active,
		"build_cursor": build_cursor_visible,
		"recover_mouse": _recover_capture_on_click,
		"build_piece_id": selected_build_id,
		"build_valid": build_preview_valid,
		"build_reason": build_preview_reason,
		"is_relocating": not _relocate_backup.is_empty(),
		"yaw_deg": yaw_deg,
		"look_fallback": not _mouse_captured() and OS.has_feature("web"),
		"vm_sway": vm_sway,
		"vm_bob_y": sin(vm_bob_phase * 2.0) * (5.0 if Vector2(velocity.x, velocity.z).length() > 0.4 else 1.5) if vm_bob_enabled else 0.0,
		"vm_equip_drop": vm_equip_drop,
	}


func _get_waypoints() -> Array[Dictionary]:
	var markers: Array[Dictionary] = []
	var pos := Vector2(global_position.x, global_position.z)
	var home := Vector2(-8.8, -3.4) - pos
	if is_submerged or home.length() >= 10.0:
		markers.append({"name": "Chòi", "offset": home, "priority": 1})
	# Starter chest + O2 sources are always findable (Dot 7).
	if bag.get_total_weight_kg() >= bag.max_weight_kg * 0.85 and not is_submerged:
		var chest_piece := nearest_chest_piece()
		if chest_piece != null:
			var chest_pos := Vector2(chest_piece.global_position.x, chest_piece.global_position.z)
			markers.append({"name": "Rương đồ (cất đồ)", "offset": chest_pos - pos, "priority": 2})
	var o2_low := survival.get_total_o2_seconds() < survival.get_max_total_o2_seconds() * 0.45
	if is_submerged or o2_low:
		var vents: Array[Vector2] = [GameConfig.HOME_VENT_POS, Vector2(ExpeditionWorld.REEF_VENT.x, ExpeditionWorld.REEF_VENT.z)]
		if world_ref != null and not world_ref.legacy_route and unlocked_gear.has("deep_suit"):
			var cave := world_ref.expedition.cave_vent
			vents.append(Vector2(cave.x, cave.z))
		var nearest := vents[0]
		for vent in vents:
			if (vent - pos).length() < (nearest - pos).length():
				nearest = vent
		var wait := world_ref.expedition.vent_cooldown(nearest) if world_ref != null and world_ref.expedition != null else 0.0
		markers.append({"name": "Bọt khí O2", "offset": nearest - pos, "priority": 3 if is_submerged else 1, "cooldown": wait})
	if not is_submerged and survival.tank_air_seconds < survival.max_tank_air_seconds * 0.45:
		var pump_offset := Vector2.INF
		for piece in world_ref.placed_pieces if world_ref != null else []:
			if is_instance_valid(piece) and piece.piece_id == "air_pump":
				var offset := Vector2(piece.global_position.x, piece.global_position.z) - pos
				if offset.length_squared() < pump_offset.length_squared():
					pump_offset = offset
		if pump_offset.is_finite():
			markers.append({"name": "Trạm bơm O2", "offset": pump_offset, "priority": 3})
	var spring := Vector2(GameConfig.FRESHWATER_SPRING_POS.x, GameConfig.FRESHWATER_SPRING_POS.z) - pos
	if not is_submerged and spring.length() < 36.0:
		markers.append({"name": "Suối", "offset": spring})
	var wreck := Vector2(GameConfig.HERO_WRECK_POS.x, GameConfig.HERO_WRECK_POS.z) - pos
	if world_ref != null and not world_ref.legacy_route:
		var exp := world_ref.expedition
		for key: String in ["survey", "observatory", "reef", "freighter", "cave"]:
			if exp.knows_site(key):
				markers.append({"name": ExpeditionWorld.SITE_NAMES[key], "offset": exp.approach(key) - pos})
		for i in exp.buoys.size():
			var buoy := exp.buoys[i]
			markers.append({"name": "Phao %d" % (i + 1), "offset": Vector2(buoy.x, buoy.z) - pos})
		if exp.daylight() < 0.45:
			for piece in world_ref.placed_pieces:
				if is_instance_valid(piece) and piece.piece_id == "beacon_lantern" and ExpeditionWorld.in_home_waters(piece.position):
					markers.append({"name": "Đèn bến", "offset": Vector2(piece.position.x, piece.position.z) - pos})
					break
		for cache in exp.caches:
			if not (cache.get_meta("storage") as InventoryContainer).is_empty_all():
				var core := bool(cache.get_meta("priority", false))
				markers.append({"name": "Phao Lõi tín hiệu" if core else "Túi trôi",
					"offset": Vector2(cache.position.x, cache.position.z) - pos, "priority": 2 if core else 0})
	elif unlocked_gear.has("dive_cutter") or (is_submerged and wreck.length() < 24.0):
		markers.append({"name": "Tàu đắm", "offset": wreck})
	return markers


func serialize_all() -> Dictionary:
	var pieces_arr: Array = []
	if world_ref != null:
		for p in world_ref.placed_pieces:
			if is_instance_valid(p):
				pieces_arr.append({
					"piece_id": p.piece_id,
					"uid": p.uid,
					"pos": [p.global_position.x, p.global_position.y, p.global_position.z],
					"yaw": p.grid_yaw_deg,
					"water_stored": p.water_stored,
					"water_prog": p.water_progress,
				})
	if not _relocate_backup.is_empty():
		var original: Vector3 = _relocate_backup["pos"]
		var piece := _relocate_backup.duplicate()
		piece["pos"] = [original.x, original.y, original.z]
		pieces_arr.append(piece)
	var collected_arr: Array = collected_pickup_uids.keys()
	return {
		"version": 2,
		"custom_respawn_uid": custom_respawn_uid,
		"pos": [global_position.x, global_position.y, global_position.z],
		"yaw": rotation.y,
		"pitch": pitch,
		"equipped_slot": equipped_slot,
		"torch_lit": torch_lit,
		"bag": bag.to_array(),
		"chest": chest.to_array(),
		"survival": survival.serialize(),
		"unlocked_gear": unlocked_gear.duplicate(),
		"wreck_hatch_cut": quest.wreck_hatch_cut,
		"signal_repaired": quest.signal_repaired,
		"quest_rewards": quest.claimed_rewards.duplicate(),
		"collected_uids": collected_arr,
		"placed_pieces": pieces_arr,
		"expedition_enabled": world_ref != null and not world_ref.legacy_route,
		"expedition": world_ref.expedition.save_state() if world_ref != null else {},
	}


func reset_session_state() -> void:
	# Starting again from Pause must not carry over a nearly due autosave,
	# a strike, or the previous game's unfinished relocation.
	_relocate_backup.clear()
	if build_mode_active:
		cancel_build_mode()
	selected_build_id = "foundation"
	build_yaw_deg = 0.0
	_autosave_timer = 0.0
	_quest_check_timer = 0.0
	_chest_tutorial_shown = false
	_bag_full_toast_shown = false
	_depth_warned = false
	_depth_gate_toast = 0.0
	_o2_guide_toast = 0.0
	_catch_cooldown = 0.0
	_sting_push = Vector3.ZERO
	strike_time = 0.0
	fast_active = false
	recovery_cache = null
	current_target = null
	current_prompt = ""
	reset_cutting()


func deserialize_all(data: Dictionary) -> void:
	if data.is_empty():
		return
	reset_session_state()
	var p_arr: Array = data.get("pos", [-15.4, 0.9, 3.2])
	global_position = Vector3(float(p_arr[0]), float(p_arr[1]), float(p_arr[2]))
	rotation.y = float(data.get("yaw", deg_to_rad(-72.0)))
	pitch = float(data.get("pitch", 0.0))
	head_pivot.rotation.x = pitch
	velocity = Vector3.ZERO

	unlocked_gear = (data.get("unlocked_gear", {}) as Dictionary).duplicate()
	survival.deserialize(data.get("survival", {}))
	custom_respawn_uid = String(data.get("custom_respawn_uid", ""))
	_apply_gear_upgrades()
	bag.from_array(data.get("bag", []))
	var stored_chest: Array = data.get("chest", [])
	var capacity := GameConfig.LARGE_CHEST_SLOT_COUNT if stored_chest.size() > GameConfig.CHEST_SLOT_COUNT else GameConfig.CHEST_SLOT_COUNT
	chest = InventoryContainer.new(capacity, 9999.0, true)
	chest.from_array(stored_chest)

	quest.wreck_hatch_cut = bool(data.get("wreck_hatch_cut", false))
	quest.signal_repaired = bool(data.get("signal_repaired", false))
	quest.claimed_rewards = (data.get("quest_rewards", {}) as Dictionary).duplicate()
	collected_pickup_uids.clear()
	for u in data.get("collected_uids", []):
		collected_pickup_uids[String(u)] = true

	if world_ref != null:
		world_ref.legacy_route = not bool(data.get("expedition_enabled", false))
		world_ref.expedition.load_state(data.get("expedition", {}), unlocked_gear.has("sail_raft"))
		world_ref.spawn_default_world_items()
		world_ref.clear_placed_pieces()
		for pd in data.get("placed_pieces", []):
			var pa: Array = pd["pos"]
			world_ref.spawn_placed_piece(
				String(pd["piece_id"]),
				Vector3(float(pa[0]), float(pa[1]), float(pa[2])),
				float(pd.get("yaw", 0.0)),
				String(pd.get("uid", "")),
				int(pd.get("water_stored", 0)),
				float(pd.get("water_prog", 0.0))
			)
		# Dot 10 migration: saves from before Dot 7 have no starter_chest
		# piece, yet the compass waypoint pointed at its fixed spot, so
		# standing 2 m away still left the chest panel locked "view only".
		var has_any_chest := false
		for piece in world_ref.placed_pieces:
			if is_instance_valid(piece) and piece.piece_id in ["chest", "large_chest"]:
				has_any_chest = true
		if not has_any_chest:
			world_ref.spawn_placed_piece("chest", Vector3(-12.6, world_ref.get_terrain_height(-12.6, -1.0), -1.0), 35.0, "starter_chest")
		if has_station("large_chest"):
			chest.expand_to(GameConfig.LARGE_CHEST_SLOT_COUNT)
		if world_ref.wreck_hatch != null:
			world_ref.wreck_hatch.set_cut_open(quest.wreck_hatch_cut)
		world_ref.expedition.set_coastal_markers(not world_ref.legacy_route, collected_pickup_uids.has(ExpeditionWorld.COASTAL_SUPPLIES))
		if world_ref.signal_tower != null:
			world_ref.signal_tower.set_tower_repaired(quest.signal_repaired)
		for wi in world_ref.world_items:
			if is_instance_valid(wi) and wi.interact_kind in ["item", "fixture"] and collected_pickup_uids.has(wi.uid):
				wi.mark_collected()

	_sync_quest_stage()
	var eq := int(data.get("equipped_slot", 0))
	if eq == 1:
		equip_torch(bool(data.get("torch_lit", false)))
	elif eq == 4 and unlocked_gear.has("dive_cutter"):
		select_cutter_tool()
	elif GameConfig.TOOL_SLOTS.has(eq) and unlocked_gear.has(GameConfig.TOOL_SLOTS[eq]):
		select_harvest_tool(eq)
	else:
		select_empty_hand()
	if equipped_slot == 4 or GameConfig.TOOL_SLOTS.has(equipped_slot):
		torch_lit = bool(data.get("torch_lit", false))
		dive_light.visible = torch_lit
	sync_dive_state()
	_emit_state()


func _emit_state() -> void:
	state_changed.emit(get_hud_state())


func _open_panel(id: String) -> void:
	set_modal_open(true)
	modal_requested.emit(id)


func nearest_chest_piece() -> PlacedPiece:
	if world_ref == null:
		return null
	var best: PlacedPiece = null
	var best_dist := INF
	for piece in world_ref.placed_pieces:
		if not is_instance_valid(piece) or piece.piece_id not in ["chest", "large_chest"]:
			continue
		if not ExpeditionWorld.in_home_waters(piece.global_position):
			continue
		var dist := Vector2(global_position.x - piece.global_position.x, global_position.z - piece.global_position.z).length()
		if dist < best_dist:
			best_dist = dist
			best = piece
	return best


func chest_distance_meters() -> float:
	var piece := nearest_chest_piece()
	if piece == null:
		return INF
	return Vector2(global_position.x - piece.global_position.x, global_position.z - piece.global_position.z).length()


func open_chest_panel() -> bool:
	if not near_station("chest"):
		return false
	set_modal_open(true)
	sound_cue.emit("chest_open")
	if not _chest_tutorial_shown:
		_chest_tutorial_shown = true
		status_toast.emit("Đây là Rương đồ: kéo món từ cột TÚI ĐỒ sang cột RƯƠNG ĐỒ để cất, kéo ngược lại để lấy. Bấm món cũng chuyển được, hoặc dùng Cất tất cả / Lấy tất cả.")
	modal_requested.emit("chest")
	return true


func near_station(id: String) -> bool:
	if id in ["bag", "journal"]:
		return true
	if world_ref == null:
		return false
	if id == "raft":
		var exp := world_ref.expedition
		return exp.raft_unlocked and (exp.piloting or global_position.distance_to(world_ref._dock_raft.position) < 3.5)
	if id == "recovery":
		return is_instance_valid(recovery_cache) and global_position.distance_to(recovery_cache.global_position) < GameConfig.CRAFT_REACH
	if id == "chest":
		var piece := nearest_chest_piece()
		return piece != null and chest_distance_meters() <= CHEST_REACH_METERS and absf(global_position.y - piece.global_position.y) <= 2.5
	for piece in world_ref.placed_pieces:
		if not is_instance_valid(piece):
			continue
		if piece.piece_id == id and global_position.distance_squared_to(piece.global_position) <= GameConfig.CRAFT_REACH * GameConfig.CRAFT_REACH:
			return true
	return false


func station_reason(id: String) -> String:
	if id == "chest":
		var dist := chest_distance_meters()
		if is_inf(dist):
			return "Chưa có Rương đồ cạnh chòi."
		return "Rương đồ còn cách %.1f m — tới trong %.1f m rồi bấm [E] hoặc [Tab] để cất/lấy đồ." % [dist, CHEST_REACH_METERS]
	if id == "raft":
		return "Chế Bè buồm rồi tới gần bè hoặc lên lái để mở khoang hàng."
	if id == "recovery":
		return "Bơi lại gần túi đồ trôi."
	return "Hãy dựng hoặc đứng gần %s để thao tác." % GameConfig.BUILD_PIECES[id]["name"]


func storage_for(id: String) -> InventoryContainer:
	match id:
		"raft": return world_ref.expedition.cargo
		"recovery": return recovery_cache.get_meta("storage") as InventoryContainer
		_: return chest


func crafting_storage(id: String) -> InventoryContainer:
	if id == "bag":
		return null
	if near_station("chest") or (world_ref != null and world_ref.legacy_route and ExpeditionWorld.in_home_waters(global_position)):
		return chest
	return null


func _recipe_station(recipe: Dictionary, context_station: String) -> String:
	var station := String(recipe["station"])
	var alternate := String(recipe.get("alternate_station", ""))
	if not alternate.is_empty() and (context_station == alternate or (context_station.is_empty() and not near_station(station) and near_station(alternate))):
		return alternate
	return station


func recipe_lock_reason(recipe: Dictionary, context_station: String = "") -> String:
	var station := _recipe_station(recipe, context_station)
	var legacy := world_ref != null and world_ref.legacy_route
	if not near_station(station) and not (legacy and has_station(station)):
		return station_reason(station)
	var blueprint := String(recipe.get("blueprint", ""))
	if String(recipe.get("gear_id", "")) == "sail_raft" and not legacy and not unlocked_gear.has("sail_raft"):
		if not world_ref.expedition.charts.has(ExpeditionWorld.COASTAL_CHART) or not collected_pickup_uids.has(ExpeditionWorld.COASTAL_SUPPLIES):
			return "Thu hồi hộp vật tư và đọc hải đồ trong tàu đắm ven bờ trước khi đóng bè."
	if not blueprint.is_empty() and not (legacy and blueprint == "observatory_blueprint") and not world_ref.expedition.charts.has(blueprint):
		return "Tìm bản vẽ trên Đảo Đá Nam." if blueprint == "observatory_blueprint" else "Tìm bản vẽ trong khoang Tàu Hàng."
	var prerequisite := String(recipe.get("requires_gear", ""))
	if not prerequisite.is_empty() and not unlocked_gear.has(prerequisite):
		return "Cần chế %s trước." % GameConfig.GEAR_NAMES.get(prerequisite, "Máy cắt cầm tay")
	return ""


func transfer_storage(id: String, withdrawing: bool, slot: int, quantity: int) -> Dictionary:
	if id not in ["chest", "raft", "recovery"]:
		return {"ok": false, "reason": "Kho không hợp lệ."}
	if id == "recovery" and not withdrawing:
		return {"ok": false, "reason": "Chỉ có thể lấy đồ từ túi thu hồi."}
	if not near_station(id):
		return {"ok": false, "reason": station_reason(id)}
	if id == "raft" and not withdrawing and slot >= 0 and slot < bag.slots.size() and bag.slots[slot].get("item_id") == "signal_core":
		return {"ok": false, "reason": "Giữ Lõi tín hiệu trong túi để mang về đảo."}
	var storage := storage_for(id)
	var result := InventoryContainer.transfer_slot(storage if withdrawing else bag, slot, bag if withdrawing else storage, quantity)
	if result["ok"]:
		sound_cue.emit("chest_take" if withdrawing else "chest_store")
		_emit_state()
	return result


# Dot 8: one-button store/take everything (quick_transfer only moved raw
# resources and was labelled so vaguely the player never found it).
func transfer_all(id: String, withdraw: bool = false) -> Dictionary:
	if id not in ["chest", "raft", "recovery"]:
		return {"ok": false, "reason": "Kho không hợp lệ."}
	if id == "recovery" and not withdraw:
		return {"ok": false, "reason": "Chỉ có thể lấy đồ từ túi thu hồi."}
	if not near_station(id):
		return {"ok": false, "reason": station_reason(id)}
	var storage := storage_for(id)
	var source := storage if withdraw else bag
	var destination := bag if withdraw else storage
	var moved := 0
	for i in source.slots.size():
		var entry: Dictionary = source.slots[i]
		if entry.is_empty():
			continue
		if id == "raft" and not withdraw and entry.get("item_id") == "signal_core":
			continue
		if InventoryContainer.transfer_slot(source, i, destination)["ok"]:
			moved += 1
	if moved > 0:
		sound_cue.emit("chest_take" if withdraw else "chest_store")
		_emit_state()
		return {"ok": true, "moved": moved, "partial": not source.is_empty_all()}
	return {"ok": false, "reason": "Không còn món nào chuyển được (túi/rương đã đầy hoặc đã trống)."}


func quick_transfer(id: String, withdraw: bool = false) -> Dictionary:
	if id not in ["chest", "raft", "recovery"]:
		return {"ok": false, "reason": "Kho không hợp lệ."}
	if not near_station(id):
		return {"ok": false, "reason": station_reason(id)}
	var storage := storage_for(id)
	var withdrawing := id == "recovery" or withdraw
	var source := storage if withdrawing else bag
	var destination := bag if withdrawing else storage
	var moved := 0
	for i in source.slots.size():
		var entry := source.slots[i]
		if entry.is_empty():
			continue
		var spec: Dictionary = GameConfig.ITEMS[entry["item_id"]]
		if not withdrawing and spec["kind"] != "resource":
			continue
		if InventoryContainer.transfer_slot(source, i, destination)["ok"]:
			moved += 1
	if moved > 0:
		sound_cue.emit("pickup")
		_emit_state()
	return {"ok": moved > 0, "reason": "Không có chồng phù hợp hoặc kho đã đầy."}


func select_harvest_tool(slot: int) -> void:
	var tool := String(GameConfig.TOOL_SLOTS[slot])
	if not unlocked_gear.has(tool):
		status_toast.emit("Chưa có %s · Xem công thức [Tab]." % GameConfig.GEAR_NAMES[tool])
		return
	if build_mode_active:
		cancel_build_mode()
	equipped_slot = slot
	# Keep the shoulder light available when using diving tools.
	vm_equip_drop = 1.0
	_emit_state()


func _tool_icon() -> String:
	match equipped_slot:
		6: return "icon_axe"
		7: return "icon_pick"
		8: return "icon_spear"
		9: return "icon_knife"
	return ""


func _harvest_power(node: HarvestNode) -> int:
	var slot := 6 if node.tool == "axe" else (7 if node.tool == "pick" else 9)
	if equipped_slot != slot or not unlocked_gear.has(GameConfig.TOOL_SLOTS[slot]):
		return 0
	var upgraded := (slot == 6 and unlocked_gear.has("iron_axe")) or (slot == 7 and unlocked_gear.has("alloy_pick"))
	if node.tier == 2 and not upgraded:
		return 0
	return 2 if upgraded else 1


func _start_strike(kind: String) -> void:
	# Distinct swing per action (Dot 7): HUD reads kind + phase and plays
	# windup -> chop/thrust -> recover, with the hit at ~55% of the arc.
	strike_kind = kind
	strike_duration = {"axe": 0.46, "pick": 0.50, "spear": 0.40, "knife": 0.32}.get(kind, 0.38)
	strike_time = strike_duration


func _sync_quest_stage() -> void:
	# On load/new game: stages already passed count as claimed, no flood.
	var placed: Array = world_ref.placed_pieces if world_ref != null else []
	var stage := String(quest.compute_objective(placed, bag, chest, unlocked_gear).get("id", "build_camp"))
	var idx := QuestModel.STAGE_ORDER.find(stage)
	for i in maxi(idx, 0):
		# Old saves lack a reward history. Preserve explicitly pending rewards.
		quest.claimed_rewards.get_or_add(QuestModel.STAGE_ORDER[i], true)
	_last_quest_stage = stage


func _check_quest_rewards() -> void:
	var placed: Array = world_ref.placed_pieces if world_ref != null else []
	var stage := String(quest.compute_objective(placed, bag, chest, unlocked_gear).get("id", "build_camp"))
	var from_idx := QuestModel.STAGE_ORDER.find(_last_quest_stage)
	var to_idx := QuestModel.STAGE_ORDER.find(stage)
	_last_quest_stage = stage
	if from_idx >= 0:
		for i in range(from_idx, to_idx):
			quest.claimed_rewards.get_or_add(QuestModel.STAGE_ORDER[i], false)

	# false means earned but awaiting space. Commit the entire bundle or
	# retry next tick, even after a reload or a change of objective.
	for done_stage: String in quest.claimed_rewards:
		if quest.claimed_rewards[done_stage] or not QuestModel.REWARDS.has(done_stage):
			continue
		if not _grant_reward(QuestModel.REWARDS[done_stage]):
			if from_idx >= 0 and to_idx > from_idx:
				status_toast.emit("Túi và rương đầy. Dọn chỗ để tự nhận thưởng nhiệm vụ.")
			continue
		quest.claimed_rewards[done_stage] = true
		status_toast.emit("Hoàn thành nhiệm vụ: %s · Thưởng %s" % [String(QuestModel.STAGE_TITLES.get(done_stage, done_stage)), QuestModel.reward_text(done_stage)])
		sound_cue.emit("craft")
		_emit_state()


func _grant_reward(items: Dictionary) -> bool:
	var trial_bag := bag.copy()
	var trial_chest := chest.copy()
	for item_id: String in items:
		var qty := int(items[item_id])
		if not trial_bag.add_item(item_id, qty)["ok"] and not trial_chest.add_item(item_id, qty)["ok"]:
			return false
	bag.from_array(trial_bag.to_array())
	chest.from_array(trial_chest.to_array())
	return true


func try_harvest() -> bool:
	if _catch_cooldown > 0.0:
		return false
	_catch_cooldown = 0.41
	_start_strike({6: "axe", 7: "pick", 9: "knife"}.get(equipped_slot, "hand"))
	_update_look_ray()
	if current_target is ExpeditionMarker and equipped_slot == 9 and current_target.marker_id == "predator":
		var predator := current_target as ExpeditionMarker
		if _within_reach(REPEL_REACH_METERS):
			world_ref.expedition.repel_predator(predator.global_position - global_position)
			sound_cue.emit("harvest_knife")
			status_toast.emit("Đã xua cá săn mồi. Bơi về sau rạn đá.")
			return true
	if not current_target is HarvestNode or not _within_reach(HARVEST_REACH_METERS):
		sound_cue.emit("snap")
		return false
	var resource := current_target as HarvestNode
	var result := resource.strike(_harvest_power(resource), bag, look_ray.get_collision_point())
	if not result["ok"]:
		status_toast.emit(String(result["reason"]))
		return false
	sound_cue.emit("harvest_" + resource.tool)
	if result["done"]:
		var loot: Array[String] = []
		for id: String in resource.yield_items:
			loot.append("+%d %s" % [resource.yield_items[id], GameConfig.ITEMS[id]["name"]])
		status_toast.emit(" · ".join(loot))
	_update_look_ray()
	_emit_state()
	return true


func _interact_expedition(marker: ExpeditionMarker) -> bool:
	var exp := world_ref.expedition
	match marker.marker_id:
		"sail_raft":
			if not exp.raft_unlocked:
				status_toast.emit(marker.prompt)
				return false
			exp.piloting = true
			exp.sail(0.0, Vector2.ZERO, self)
			rotation.y = world_ref._dock_raft.rotation.y
			pitch = 0.0
			head_pivot.rotation.x = pitch
		"pier_mooring_post":
			if not exp.recall_raft():
				status_toast.emit("Cọc neo dùng để kéo bè khi bè ở cách bến hơn 18 m.")
				return false
			status_toast.emit("Đã kéo Bè buồm về bến.")
		ExpeditionWorld.COASTAL_SUPPLIES:
			if not quest.wreck_hatch_cut or world_ref.legacy_route or collected_pickup_uids.has(marker.marker_id):
				return false
			var trial := bag.copy()
			for item: String in ExpeditionWorld.SUPPLIES:
				var result := trial.add_item(item, ExpeditionWorld.SUPPLIES[item])
				if not result["ok"]:
					status_toast.emit(String(result["reason"]))
					return false
			bag.from_array(trial.to_array())
			collected_pickup_uids[marker.marker_id] = true
			exp.set_coastal_markers(true, true)
			status_toast.emit("Đã lấy 3 Sắt tái chế, 2 Cao su và 1 Pin kín nước.")
		ExpeditionWorld.COASTAL_CHART:
			if not quest.wreck_hatch_cut or world_ref.legacy_route:
				return false
			exp.charts[marker.marker_id] = true
			status_toast.emit("Đã ghi hải đồ thuyền trưởng [J]. Kiểm tra hộp vật tư trong khoang.")
		"cave_survey_note":
			exp.charts[marker.marker_id] = true
			status_toast.emit("Đã lưu ghi chép cuối cùng vào Nhật ký [J].")
		"survey_journal":
			exp.charts[marker.marker_id] = true
			status_toast.emit("Nhật ký: Tàu Hàng đông nam Rạn Ngoài, sâu 33 m. Mang Máy cắt nhiệt.")
		"observatory_blueprint":
			exp.charts[marker.marker_id] = true
			status_toast.emit("Đã nhận bản vẽ Chân vịt, Bình khí lớn và Balo tại Bàn chế tạo.")
		"pressure_blueprint":
			if not exp.inside_freighter(head_pivot.global_position):
				return false
			exp.charts[marker.marker_id] = true
			status_toast.emit("Đã nhận bản vẽ chịu áp suất. Chế tại Bàn nghiên cứu.")
		"recovery":
			recovery_cache = marker
			_open_panel("recovery")
		_:
			return false
	sound_cue.emit("pickup")
	_emit_state()
	return true


func try_deploy_buoy() -> bool:
	if world_ref == null or not is_submerged:
		status_toast.emit("Thả phao dẫn đường khi đang lặn.")
		return false
	if world_ref.expedition.buoys.size() >= 48:
		status_toast.emit("Đã đặt đủ 48 phao trên bản đồ.")
		return false
	if not bag.remove_item("nav_buoy", 1):
		status_toast.emit("Chế phao tại Túi đồ [Tab] từ cao su và sợi dừa.")
		return false
	world_ref.expedition.deploy_buoy(head_pivot.global_position + (-head_pivot.global_basis.z) * 0.95)
	status_toast.emit("Đã đánh dấu Phao %d · Bản đồ [M]" % world_ref.expedition.buoys.size())
	sound_cue.emit("build")
	return true


func try_sleep() -> bool:
	if world_ref == null or is_submerged:
		return false
	var nearest_hammock: PlacedPiece
	for piece in world_ref.placed_pieces:
		if is_instance_valid(piece) and piece.piece_id == "hammock" and piece.global_position.distance_to(global_position) <= 3.0:
			if nearest_hammock == null or piece.global_position.distance_squared_to(global_position) < nearest_hammock.global_position.distance_squared_to(global_position):
				nearest_hammock = piece
	if nearest_hammock:
		return _rest_at_hammock(nearest_hammock)
	var under_roof := global_position.distance_to(Vector3(-7.6, 1.0, -3.3)) < 5.0
	for piece in world_ref.placed_pieces:
		if is_instance_valid(piece) and piece.piece_id == "roof":
			under_roof = under_roof or (Vector2(global_position.x - piece.position.x, global_position.z - piece.position.z).length() < 1.5 and absf(piece.position.y - global_position.y) < 3.5)
	if not under_roof:
		status_toast.emit("Đứng dưới chòi cũ hoặc mái tự dựng để ngủ [N].")
		return false
	if world_ref.expedition.daylight() > 0.45:
		status_toast.emit("Trời còn sáng. Quay lại mái che sau hoàng hôn.")
		return false
	world_ref.expedition.clock = 122.0
	survival.health = minf(100.0, survival.health + 22.0)
	status_toast.emit("Đã nghỉ đến sáng · Hồi 22 máu.")
	return true


func apply_predator_bite(away: Vector3) -> void:
	apply_wildlife_hit(away, 15.0)


func apply_wildlife_hit(away: Vector3, damage: float) -> void:
	survival.health = maxf(0.0, survival.health - damage)
	_sting_push = away.normalized() * 2.6
	sound_cue.emit("sting")


func _drop_recovery_bag() -> void:
	var cache := InventoryContainer.new(GameConfig.BAG_SLOT_COUNT, 9999.0, true)
	var exp := world_ref.expedition
	for i in range(exp.caches.size() - 1, -1, -1):
		var old := exp.caches[i]
		if (old.get_meta("storage") as InventoryContainer).is_empty_all():
			exp.caches.remove_at(i)
			old.queue_free()
	for i in bag.slots.size():
		var entry := bag.slots[i]
		if not entry.is_empty() and not GameConfig.ITEMS[entry["item_id"]].get("quest_protected", false):
			InventoryContainer.transfer_slot(bag, i, cache)
	if not cache.is_empty_all():
		exp.drop_cache(global_position, cache)
	if not ExpeditionWorld.in_home_waters(global_position):
		var cores := bag.count_item("signal_core")
		if cores > 0:
			var priority := InventoryContainer.new(GameConfig.BAG_SLOT_COUNT, 9999.0, true)
			priority.add_item("signal_core", cores)
			bag.remove_item("signal_core", cores)
			exp.drop_cache(global_position, priority, true)


func _expedition_objective() -> Dictionary:
	var exp := world_ref.expedition
	if not exp.raft_unlocked and (not exp.charts.has(ExpeditionWorld.COASTAL_CHART) or not collected_pickup_uids.has(ExpeditionWorld.COASTAL_SUPPLIES)):
		var wreck := Vector2(GameConfig.HERO_WRECK_POS.x, GameConfig.HERO_WRECK_POS.z)
		var instruction := "Qua vòm đá. Nạp đầy bình ở trạm bơm, cầm Máy cắt [5] và giữ [E] để mở khoang. Cột bọt khí giữa đường ra tàu đắm nạp thêm khí."
		if quest.wreck_hatch_cut:
			instruction = "Vào khoang tàu ven bờ. Thu hồi hộp vật tư và đọc hải đồ [E]."
		return {"text": instruction, "target": "Tàu đắm ven bờ", "destination": wreck}
	if not exp.raft_unlocked:
		return {"text": "Chế Bè buồm ở Bàn chế tạo (cần 5 gỗ trôi — chặt Thân gỗ dạt ở rừng phía Tây bằng Rìu [7]), rồi lấy bè tại cầu tàu.", "target": "Cầu tàu", "destination": Vector2(ExpeditionWorld.DOCK.x, ExpeditionWorld.DOCK.z)}
	if not exp.charts.has("survey_journal"):
		return {"text": "Lái bè tới Đảo Đông Bắc và đọc nhật ký khảo sát [E]. Dùng Rìu [7] phá thùng xác thuyền lấy sắt, gỗ cứng và cao su. Cất đồ nặng vào khoang bè [K].", "target": "Đảo Đông Bắc", "destination": GameConfig.NORTHEAST_ISLAND}
	if not exp.charts.has("observatory_blueprint"):
		return {"text": "Ghé Đảo Đá Nam lấy bản vẽ Bình khí lớn, Chân vịt và Balo.", "target": "Đảo Đá Nam", "destination": GameConfig.SOUTH_ISLAND}
	if not unlocked_gear.has("thermal_cutter"):
		return {"text": "Chế Chân vịt, Bình khí lớn và Balo ở Bàn chế tạo rồi chế Máy cắt nhiệt. Tìm đồng và cao su ở rạn. Thiếu cao su, dùng Rìu [7] phá thùng xác thuyền trên Đảo Đông Bắc.", "target": "Rạn Ngoài", "destination": GameConfig.OUTER_REEF}
	if not exp.charts.has("pressure_blueprint"):
		if exp.thermal_hatch.is_cut:
			if not exp.inside_freighter(head_pivot.global_position):
				return {"text": "Cửa Nam đã mở. Lặn xuống 33 m rồi bơi về Bắc vào khoang.", "target": "Tàu Hàng", "destination": exp.approach("freighter")}
			var plan := exp.pressure_blueprint.global_position
			return {"text": "Qua cửa Nam đã mở, bơi dọc khoang về Bắc. Lấy pin, linh kiện và bản vẽ áp suất [E].", "target": "Bản vẽ áp suất", "destination": Vector2(plan.x, plan.z)}
		return {"text": "Lặn tới 33 m ngoài cửa Nam, nhìn về Bắc. Giữ [E] 2,2 giây với Máy cắt nhiệt [5]. Lấy pin, linh kiện, bản vẽ. Mở chốt phía Bắc để thoát. Bọt khí ở Rạn Ngoài.", "target": "Tàu Hàng", "destination": exp.approach("freighter")}
	if exp.inside_freighter(head_pivot.global_position):
		var hatch := exp.return_hatch.global_position
		var instruction := "Kiểm tra pin và 2 linh kiện. Mở chốt phía Bắc từ trong khoang [E] rồi bơi ra trước khi trồi lên."
		if exp.return_hatch.is_cut:
			instruction = "Bơi qua cửa Bắc đã mở trước khi trồi lên [Space]."
		return {"text": instruction, "target": "Cửa Bắc", "destination": Vector2(hatch.x, hatch.z)}
	if not unlocked_gear.has("deep_suit"):
		return {"text": "Dựng Bàn nghiên cứu [B] (gỗ trôi 4 + đồng 1 + thạch anh 1) rồi chế Đồ chịu áp suất sâu từ pin và linh kiện trong tàu hàng. Chế phao ở Túi [Tab], thả bằng [G] ở cửa hang."}
	if _under_cave_roof():
		return {"text": "Bơi về Đông theo nhánh phải tới bệ Lõi tín hiệu. Giữ độ sâu 50–55 m. Lối ra ở phía Tây.", "target": "Lõi tín hiệu", "destination": ExpeditionWorld.CAVE_CORE}
	var budget := floori(normal_swim_seconds(survival.get_max_total_o2_seconds(), 55.0))
	return {"text": "Bơm đầy bình. Lặn xuống 50 m ở cửa Tây, bơi về Đông theo nhánh phải. Ở 55 m, cả bình và hơi thở đủ khoảng %d giây bơi thường. Titan không bắt buộc." % budget, "target": "Hang Ngầm", "destination": exp.approach("cave")}


func _under_cave_roof() -> bool:
	return is_submerged and world_ref != null and not world_ref.legacy_route and world_ref.expedition.inside_cave(head_pivot.global_position)


func take_vent_air(amount: float) -> bool:
	var before := survival.tank_air_seconds
	if not survival.receive_vent_air(amount):
		return false
	var rate := SurvivalModel.air_use_per_second_at_depth(survival.depth_meters) * _air_multiplier()
	var extra := (survival.tank_air_seconds - before) / rate
	status_toast.emit("Bọt khí O2 · Thêm khoảng %.1f giây ở độ sâu và tốc độ hiện tại." % extra)
	sound_cue.emit("surface")
	return true


func sync_dive_state() -> void:
	var depth := maxf(0.0, GameConfig.WATER_SURFACE_Y - head_pivot.global_position.y)
	is_submerged = depth > 0.04
	is_in_water_body = global_position.y < GameConfig.WATER_SURFACE_Y - 0.3
	survival.submerged = is_submerged
	survival.depth_meters = depth if is_submerged else 0.0


func normal_swim_seconds(oxygen: float, depth: float) -> float:
	return oxygen / (SurvivalModel.air_use_per_second_at_depth(depth) * _gear_air_factor())


func _gear_air_factor() -> float:
	return 0.85 if unlocked_gear.has("trim_ballast") else 1.0


func _air_multiplier() -> float:
	return _gear_air_factor() * (GameConfig.FAST_SWIM_AIR_MULTIPLIER if fast_active and is_submerged else 1.0)


func _step_breathing(delta: float) -> void:
	# Breathing in every state (Dot 7): calm on land, rhythmic at the
	# surface, fast when tired/sprinting, regulator + gasp underwater.
	_breathing_timer -= delta
	if _breathing_timer > 0.0:
		return
	var low_o2 := survival.get_total_o2_seconds() < survival.get_max_total_o2_seconds() * 0.25
	if is_submerged:
		_breathing_timer = 2.0 if low_o2 else 3.6
		sound_cue.emit("breath_gasp" if low_o2 else "regulator")
	elif fast_active or survival.sprint_exhausted or survival.stamina < 30.0:
		_breathing_timer = 1.5
		sound_cue.emit("breath_tired")
	elif is_in_water_body:
		_breathing_timer = 2.6
		sound_cue.emit("breath_swim")
	elif Vector2(velocity.x, velocity.z).length() > 0.6:
		_breathing_timer = 3.4
		sound_cue.emit("breath_calm")
	else:
		_breathing_timer = 5.0
		sound_cue.emit("breath_calm")


func consume_quick_heal() -> Dictionary:
	for index in bag.slots.size():
		if bag.slots[index].get("item_id") == "coral_salve":
			var result := use_bag_slot(index)
			if not result["ok"]:
				status_toast.emit(String(result["reason"]))
			return result
	status_toast.emit("Chưa có Gel sơ cứu san hô. Chế tại Bếp lửa hoặc Bàn nghiên cứu.")
	return {"ok": false}


func _rest_at_hammock(hammock: PlacedPiece) -> bool:
	if is_submerged:
		return false
	custom_respawn_uid = hammock.uid
	if world_ref.expedition.daylight() > 0.45:
		status_toast.emit("Đã chọn Võng làm điểm hồi sinh. Quay lại lúc trời tối để nghỉ.")
		return true
	world_ref.expedition.clock = 122.0
	survival.health = minf(GameConfig.MAX_HEALTH, survival.health + 40.0)
	status_toast.emit("Đã nghỉ đến sáng tại Võng · Hồi tối đa 40 máu.")
	_emit_state()
	return true


func _find_respawn_hammock() -> PlacedPiece:
	if custom_respawn_uid.is_empty():
		return null
	for piece in world_ref.placed_pieces:
		if is_instance_valid(piece) and piece.piece_id == "hammock" and piece.uid == custom_respawn_uid:
			return piece
	return null


func _pending_core_cache() -> ExpeditionMarker:
	if bag.count_item("signal_core") > 0:
		return null
	for cache in world_ref.expedition.caches:
		if is_instance_valid(cache) and cache.get_meta("priority", false):
			if (cache.get_meta("storage") as InventoryContainer).count_item("signal_core") > 0:
				return cache
	return null


func try_drop_bait() -> bool:
	if not is_submerged or world_ref == null:
		status_toast.emit("Thả mồi [Q] khi đang lặn.")
		return false
	if not bag.remove_item("raw_fish", 1):
		status_toast.emit("Cần 1 Cá tươi để thả mồi.")
		return false
	world_ref.expedition.drop_bait(head_pivot.global_position - head_pivot.global_basis.z * 2.4)
	status_toast.emit("Đã thả mồi cá · 10 giây.")
	sound_cue.emit("splash")
	_emit_state()
	return true


func reset_cutting() -> void:
	if is_instance_valid(_cut_hatch):
		_cut_hatch.cut_progress = 0.0
	_cut_hatch = null
	_cut_active = false
	_cut_effect_timer = 0.0
	_cut_requires_release = _cut_button_held()


func _cut_button_held() -> bool:
	return Input.is_action_pressed("interact") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)


func _step_cutting(delta: float, held: bool) -> void:
	if not held:
		_cut_requires_release = false
	var aimed := current_target as LockedHatch
	var can_cut := held and not _cut_requires_release and equipped_slot == 4 and not build_mode_active
	if can_cut and is_instance_valid(aimed):
		can_cut = not aimed.is_cut and aimed.required_gear != "inside" and unlocked_gear.has(aimed.required_gear)
	else:
		can_cut = false
	if can_cut and _cut_hatch != aimed:
		if is_instance_valid(_cut_hatch):
			_cut_hatch.cut_progress = 0.0
		_cut_hatch = aimed
	_cut_active = can_cut
	if not is_instance_valid(_cut_hatch):
		return
	if not can_cut:
		_cut_hatch.cut_progress = maxf(0.0, _cut_hatch.cut_progress - LockedHatch.CUT_DECAY_PER_SEC * delta)
		_cut_effect_timer = 0.0
		if _cut_hatch.cut_progress <= 0.0:
			_cut_hatch = null
		return
	_cut_hatch.cut_progress = minf(LockedHatch.CUT_SECONDS, _cut_hatch.cut_progress + delta)
	_cut_effect_timer -= delta
	if _cut_effect_timer <= 0.0:
		_cut_effect_timer = 0.18
		_cut_hatch.emit_cut_sparks(look_ray.get_collision_point(), is_submerged)
		sound_cue.emit("cutting")
	if _cut_hatch.cut_progress >= LockedHatch.CUT_SECONDS:
		_finish_cutting(_cut_hatch)


func _finish_cutting(hatch: LockedHatch) -> void:
	hatch.set_cut_open(true)
	reset_cutting()
	_cut_requires_release = true
	if hatch == world_ref.wreck_hatch:
		quest.wreck_hatch_cut = true
		status_toast.emit("Đã mở khoang. Bơi vào lấy Lõi tín hiệu." if world_ref.legacy_route else "Đã mở khoang. Tìm hộp vật tư và hải đồ.")
	else:
		status_toast.emit("Đã cắt cửa nhiệt. Tìm bản vẽ áp suất và chốt thoát ở cuối khoang.")
	sound_cue.emit("craft")


func _hunt_blocker(animal: WildlifeAnimal) -> String:
	if animal.species == "shark" and (equipped_slot != 8 or not unlocked_gear.has("reef_spear")):
		return "Cần Lao săn gia cố [9]"
	if equipped_slot not in [6, 8, 9] or not unlocked_gear.has(GameConfig.TOOL_SLOTS[equipped_slot]):
		return "Trang bị lao [9], rìu [7] hoặc dao [0]"
	if not _within_reach(3.7 if equipped_slot == 8 else 2.15):
		return "Lại gần hơn để săn"
	return ""


func _try_hunt_targeted() -> bool:
	_update_look_ray()
	var animal := current_target as WildlifeAnimal
	if not is_instance_valid(animal):
		return false
	if animal.health <= 0:
		status_toast.emit(current_prompt)
		return true
	if _catch_cooldown > 0.0:
		return true
	var reason := _hunt_blocker(animal)
	if reason != "":
		status_toast.emit(reason)
		return true
	var upgraded_spear := equipped_slot == 8 and unlocked_gear.has("reef_spear")
	var damage := 1
	if equipped_slot == 8:
		damage = 3 if upgraded_spear else 2
	elif equipped_slot == 6 and unlocked_gear.has("iron_axe"):
		damage = 2
	_catch_cooldown = 0.45
	_start_strike("spear" if equipped_slot == 8 else ("axe" if equipped_slot == 6 else "knife"))
	if animal.strike(damage, animal.position - global_position):
		sound_cue.emit("snap")
		if animal.health == 0:
			status_toast.emit("[E] Lấy thịt rồi mang về Bếp lửa để nướng." if _within_pickup_reach() else "Lại gần để lấy thịt.")
	_update_look_ray()
	_emit_state()
	return true


func _quick_food_icon() -> String:
	for id in QUICK_FOODS:
		if bag.count_item(id) > 0:
			return GameConfig.ITEMS[id]["icon"]
	return "icon_cooked_fish"


func _quick_food_count() -> int:
	var total := 0
	for id in QUICK_FOODS:
		total += bag.count_item(id)
	return total
