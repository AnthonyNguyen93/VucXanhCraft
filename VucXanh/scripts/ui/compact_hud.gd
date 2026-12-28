class_name CompactHud
extends Control

## Dive instruments, off-center tool poses, and gameplay overlays.

signal resume_requested
signal save_requested
signal new_game_requested
signal continue_game_requested
signal quit_requested
signal danger_cue

var _vm_layer: CanvasLayer
var _vm_sprite: TextureRect
var _vm_held_tool: TextureRect
var _tool_texture_id := ""
var _vm_beam: Control
var _tex_empty: Texture2D
var _tex_torch_off: Texture2D
var _tex_cutter: Texture2D
var _tex_build: Texture2D
var _stone_tool_poses: Dictionary = {}
var _forged_tool_poses: Dictionary = {}

var _hud_layer: CanvasLayer
var _compass_panel: PanelContainer
var _compass_label: Label
var _waypoint_label: Label
var _look_hint: PanelContainer
var _danger_edge: ColorRect
var _danger_level := 0.0
var _danger_time := 0.0
var _danger_sound_cooldown := 0.0
var _objective_panel: PanelContainer
var _objective_label: Label
var _prompt_panel: PanelContainer
var _prompt_label: Label
var _cut_bar: ProgressBar

var _build_panel: PanelContainer
var _build_status_label: Label
var _build_controls: Label
var _look_hint_label: Label
var _build_buttons: Array[Button] = []

var _vitals_panel: PanelContainer
var _o2_section: VBoxContainer
var _o2_label: Label
var _o2_sec_label: Label
var _o2_bar: ProgressBar
var _depth_row: HBoxContainer
var _depth_label: Label
var _hp_label: Label
var _hp_bar: ProgressBar
var _thirst_label: Label
var _thirst_bar: ProgressBar
var _hunger_label: Label
var _hunger_bar: ProgressBar
var _weight_label: Label
var _stamina_row: HBoxContainer
var _stamina_bar: ProgressBar
var _well_fed_label: Label

var _food_icon: TextureRect
var _food_icon_id := "icon_cooked_fish"
var _hotbar_root: HBoxContainer
var _slot_panels: Array[PanelContainer] = []
var _slot_badges: Array[Label] = []

var _notices: VBoxContainer
var _alert_panel: PanelContainer
var _alert_label: Label
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_timer: float = 0.0

var _pause_backdrop: ColorRect
var _pause_context: Label
var _title_backdrop: ColorRect
var _title_error: Label
var _new_btn: Button
var _continue_btn: Button
var _victory_backdrop: ColorRect
var _quest_board_backdrop: ColorRect
var craft_panel: InventoryCraftPanel
var map_panel: ExpeditionMap

var _font_reg: Font
var _font_bold: Font
var _diver: FirstPersonDiver


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font_reg = load("res://assets/fonts/UiFont-Regular.ttf")
	_font_bold = load("res://assets/fonts/UiFont-Bold.ttf")

	_tex_empty = load("res://assets/art/hand_idle.webp")
	_tex_torch_off = load("res://assets/art/hand_torch.webp")
	_tex_cutter = load("res://assets/art/hand_cutter.webp")
	_tex_build = load("res://assets/art/hand_blueprint.webp")
	_stone_tool_poses = _load_hand_sheet("res://assets/art/hand_stone_tools.png")
	_forged_tool_poses = _load_hand_sheet("res://assets/art/hand_forged_tools.png")

	_build_centered_viewmodel()
	_build_compact_hud()

	craft_panel = InventoryCraftPanel.new()
	craft_panel.name = "InventoryCraftPanel"
	_hud_layer.add_child(craft_panel)
	craft_panel.close_requested.connect(func():
		if _diver != null:
			_diver.set_modal_open(false)
	)
	map_panel = ExpeditionMap.new()
	_hud_layer.add_child(map_panel)
	map_panel.close_requested.connect(func(): _diver.set_modal_open(false))


func bind_diver(d: FirstPersonDiver) -> void:
	_diver = d
	craft_panel.bind_diver(d)
	map_panel.diver = d


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast_panel != null:
			_toast_panel.visible = false
	var warning_active := _danger_level > 0.0 and _diver != null and not (_diver.is_paused or _diver.is_modal_open)
	_danger_edge.visible = warning_active
	if warning_active:
		_danger_time += delta
		_danger_edge.modulate.a = _danger_level * (0.12 + 0.12 * (0.5 + 0.5 * sin(_danger_time * TAU * 0.85)))
		_danger_sound_cooldown -= delta
		if _danger_sound_cooldown <= 0.0:
			_danger_sound_cooldown = 6.0
			danger_cue.emit()
	else:
		_danger_sound_cooldown = 0.0


func _position_notices() -> void:
	var top := _compass_panel.get_rect().end.y + 6.0
	if _build_panel.visible:
		top = maxf(top, _build_panel.get_rect().end.y + 8.0)
	_notices.position.y = top


func show_toast(msg: String, duration: float = 3.2) -> void:
	if msg.is_empty():
		return
	if _title_backdrop.visible:
		_title_error.text = msg
		_title_error.show()
		return
	_toast_label.text = msg
	_toast_panel.visible = true
	_toast_timer = duration
	_position_notices()


func show_title_screen(has_save: bool) -> void:
	_title_error.hide()
	get_viewport().disable_3d = true
	_title_backdrop.visible = true
	_continue_btn.visible = has_save
	_continue_btn.disabled = not has_save
	if _diver != null:
		_diver.title_input_locked = true
		_diver.set_modal_open(true)
		if has_save:
			_continue_btn.grab_focus()
		else:
			_new_btn.grab_focus()


func hide_title_screen() -> void:
	get_viewport().disable_3d = false
	_title_backdrop.visible = false
	if _diver != null:
		_diver.title_input_locked = false
		_diver.set_modal_open(_quest_board_backdrop.visible)


func set_pause_visible(vis: bool) -> void:
	if _title_backdrop.visible:
		_pause_backdrop.visible = false
		return
	_pause_backdrop.visible = vis
	if not vis:
		_pause_context.hide()


func show_pause_context(message: String) -> void:
	_pause_context.text = message
	_pause_context.show()


func show_victory_screen() -> void:
	_victory_backdrop.visible = true
	if _diver != null:
		_diver.set_modal_open(true)


func open_modal(tab_id: String) -> void:
	if tab_id.is_empty():
		_victory_backdrop.hide()
		map_panel.hide()
		craft_panel.close_panel()
	elif tab_id == "map":
		map_panel.show_map()
	else:
		craft_panel.open_tab(tab_id)


func apply_state(st: Dictionary) -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 1.0 or vp.y <= 1.0:
		vp = Vector2(1280.0, 720.0)
	var sc := vp.y / 720.0

	# Tool poses follow the hand on the right side.
	var slot := int(st.get("equipped_slot", 0))
	var lit := bool(st.get("torch_lit", false))
	if slot == 1:
		_vm_sprite.texture = _tex_torch_off
	elif slot == 4:
		_vm_sprite.texture = _tex_cutter
	elif slot == 5:
		_vm_sprite.texture = _tex_build
	else:
		_vm_sprite.texture = _tex_empty

	var sp_size := Vector2(352.0, 352.0) * sc
	var sway: Vector2 = st.get("vm_sway", Vector2.ZERO)
	var bob_y := float(st.get("vm_bob_y", 0.0))
	var drop_y := float(st.get("vm_equip_drop", 0.0)) * 40.0 * sc
	var pos := Vector2(
		vp.x - sp_size.x + (24.0 + sway.x * 0.55) * sc,
		vp.y - sp_size.y + (49.0 + bob_y * 0.65) * sc + sway.y * 0.55 * sc + drop_y
	)
	# Swing arcs (Dot 7): phase 0..1 = windup -> hit (~55%) -> recover.
	# Each action reads differently: axe chops diagonally, pick drops
	# vertically, spear thrusts forward, knife slashes, hand grabs.
	var phase := float(st.get("strike", 0.0))
	var kind := String(st.get("strike_kind", "hand"))
	var wind := sin(clampf(phase / 0.38, 0.0, 1.0) * PI * 0.5) if phase < 0.38 else 1.0
	var chop := sin(clampf((phase - 0.38) / 0.30, 0.0, 1.0) * PI * 0.5) if phase >= 0.38 else 0.0
	var recover := clampf((phase - 0.68) / 0.32, 0.0, 1.0)
	var arc := Vector2.ZERO
	var arc_rot := 0.0
	match kind:
		"axe":
			arc = Vector2(70.0, -95.0) * wind + Vector2(-230.0, 190.0) * chop
			arc_rot = 0.62 * wind - 1.25 * chop
		"pick":
			arc = Vector2(25.0, -130.0) * wind + Vector2(-70.0, 235.0) * chop
			arc_rot = 0.35 * wind - 0.95 * chop
		"spear":
			arc = Vector2(85.0, 35.0) * wind + Vector2(-265.0, -95.0) * chop
			arc_rot = 0.18 * wind - 0.30 * chop
		"knife":
			arc = Vector2(55.0, -60.0) * wind + Vector2(-190.0, 130.0) * chop
			arc_rot = 0.45 * wind - 0.90 * chop
		_:
			arc = Vector2(30.0, -45.0) * wind + Vector2(-150.0, 80.0) * chop
			arc_rot = 0.30 * wind - 0.60 * chop
	arc = arc.lerp(Vector2.ZERO, recover * recover)
	arc_rot = lerpf(arc_rot, 0.0, recover * recover)
	if phase > 0.55 and phase < 0.72:
		arc += Vector2(sin(phase * 220.0), cos(phase * 190.0)) * 5.0  # impact judder
	if st.get("cut_active", false):
		var cutting_time := float(st.get("cut_fraction", 0.0)) * LockedHatch.CUT_SECONDS
		pos += Vector2(sin(cutting_time * 68.0), cos(cutting_time * 51.0)) * 3.5 * sc
	pos += arc * sc
	_vm_sprite.position = pos
	_vm_sprite.size = sp_size
	_vm_sprite.rotation = sway.x * 0.003 + arc_rot
	var tool_id := String(st.get("tool_icon", ""))
	if _stone_tool_poses.has(tool_id):
		var poses := _forged_tool_poses if st.get("forged_tool", false) and not _forged_tool_poses.is_empty() else _stone_tool_poses
		_vm_sprite.texture = poses[tool_id]
		tool_id = ""
	if _tool_texture_id != tool_id:
		_vm_held_tool.texture = DiveTheme.icon(tool_id) if not tool_id.is_empty() else null
		_tool_texture_id = tool_id
	_vm_held_tool.visible = not tool_id.is_empty()
	_vm_held_tool.size = Vector2(184, 184) * sc
	_vm_held_tool.position = pos + Vector2(14, 20) * sc
	_vm_held_tool.rotation = _vm_sprite.rotation

	var beam := _vm_beam as _CenterBeamScatter
	if beam != null:
		beam.active = lit
		beam.submerged = bool(st.get("submerged", false))
		var lens := Vector2(0.14, 0.26) * sp_size
		beam.lens_pos = pos + lens.rotated(_vm_sprite.rotation)
		beam.target_pos = vp * 0.5
		beam.queue_redraw()

	# 2. Compass + single-line Vietnamese Objective
	var yaw := float(st.get("yaw_deg", 0.0))
	_compass_label.text = "·   │   %s   %03d°   │   ·" % [_cardinal_vi(yaw), posmod(roundi(yaw), 360)]
	var markers: Array[String] = []
	var waypoints: Array = st.get("waypoints", []).duplicate()
	waypoints.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var pa := int(a.get("priority", 0))
		var pb := int(b.get("priority", 0))
		return pa > pb if pa != pb else a["offset"].length_squared() < b["offset"].length_squared())
	for marker: Dictionary in waypoints:
		if markers.size() >= 3:
			break
		var offset: Vector2 = marker["offset"]
		var bearing := fposmod(rad_to_deg(atan2(offset.x, -offset.y)), 360.0)
		var turn := wrapf(bearing - yaw, -180.0, 180.0)
		var arrow := "↑" if absf(turn) < 12.0 else ("←" if turn < 0.0 else "→")
		var cooldown := ceili(float(marker.get("cooldown", 0.0)))
		var wait := " (chờ %ds)" % cooldown if cooldown > 0 else ""
		markers.append("%s %s %d m%s" % [arrow, marker["name"], roundi(offset.length()), wait])
	_waypoint_label.text = "   ·   ".join(markers)
	_waypoint_label.visible = not markers.is_empty()
	var objective := String(st.get("objective_text", ""))
	var offset: Vector2 = st.get("objective_offset", Vector2.ZERO)
	var distance := offset.length()
	var target_name := String(st.get("objective_target_name", ""))
	if not target_name.is_empty() and distance >= 2.0:
		var bearing := fposmod(rad_to_deg(atan2(offset.x, -offset.y)), 360.0)
		objective += "\n%s · %s %03d° · %d m" % [target_name, _cardinal_vi(bearing), posmod(roundi(bearing), 360), roundi(distance)]
	_objective_label.text = objective

	# 3. Look-at interaction prompt beside crosshair
	var prompt := String(st.get("prompt_text", ""))
	_prompt_panel.visible = not prompt.is_empty() and not bool(st.get("build_active", false))
	var cut_fraction := float(st.get("cut_fraction", 0.0))
	_cut_bar.visible = _prompt_panel.visible and cut_fraction > 0.0
	_cut_bar.value = cut_fraction
	if _prompt_panel.visible:
		if st.get("cut_active", false):
			prompt = "Đang cắt cửa khoang… %d%%" % floori(cut_fraction * 100.0)
		elif cut_fraction > 0.0:
			prompt = "Giữ để cắt tiếp · %d%%" % floori(cut_fraction * 100.0)
		_prompt_label.text = prompt

	# 4. Build Mode Bar along top-center (zero overlap with centered hand or crosshair!)
	var b_active := bool(st.get("build_active", false))
	_build_panel.visible = b_active
	_look_hint.visible = not b_active and not _quest_board_backdrop.visible and bool(st.get("look_fallback", false))
	_look_hint_label.text = "Bấm vào cảnh để lấy lại chuột" if st.get("recover_mouse", false) else "Nhìn: giữ chuột phải kéo hoặc dùng phím mũi tên"
	if b_active:
		_build_controls.text = "Bấm để chọn · Kéo chuột phải để nhìn · [T] Về ngắm · [R] Xoay · [B] Đóng" if st.get("build_cursor", false) else "Cuộn: chọn · [T] Mở con trỏ · [R] Xoay · Chuột trái: đặt · [B/Esc] Đóng"
		if st.get("look_fallback", false) and not st.get("build_cursor", false):
			_build_controls.text = "Kéo chuột phải: nhìn · Cuộn: chọn · [T] Con trỏ · [R] Xoay · Chuột trái: đặt"
	if st.get("piloting", false):
		_prompt_label.text = "[W/S] Tiến/lùi · [A/D] Lái · [K] Kho · [E] Rời"
		_prompt_panel.visible = true
	_objective_panel.visible = not b_active and not _objective_label.text.is_empty()
	if b_active:
		var sel_pid := String(st.get("build_piece_id", "foundation"))
		for i in _build_buttons.size():
			if i < GameConfig.BUILD_ORDER.size():
				var pid := String(GameConfig.BUILD_ORDER[i])
				_build_buttons[i].modulate = Color("#FFE39F") if pid == sel_pid else Color(0.84, 0.92, 0.94, 0.86)
				_build_buttons[i].disabled = bool(st.get("is_relocating", false))
		var spec: Dictionary = GameConfig.BUILD_PIECES.get(sel_pid, {})
		var cost: Dictionary = spec.get("cost", {})
		var c_parts: Array[String] = []
		for k in cost.keys():
			c_parts.append("%s %d" % [String(GameConfig.ITEMS[k]["name"]), int(cost[k])])
		var b_valid := bool(st.get("build_valid", false))
		var prefix := "Di dời " if bool(st.get("is_relocating", false)) else ""
		_build_status_label.add_theme_color_override("font_color", Color("#91ECC8") if b_valid else Color("#F5978E"))
		var status := "Sẵn sàng đặt" if b_valid else String(st.get("build_reason", "Chưa thể đặt"))
		_build_status_label.text = "%s%s  ·  %s  ·  %s" % [prefix, String(spec.get("name", sel_pid)), ", ".join(c_parts), status]

	# 5. Low-water guided alert vs O2/vitals prominence
	var submerged := bool(st.get("submerged", false))
	var max_o2 := maxf(1.0, float(st.get("max_o2_seconds", 148.0)))
	var o2 := clampf(float(st.get("o2_seconds", max_o2)), 0.0, max_o2)
	var tank := float(st.get("tank_seconds", 0.0))
	var max_tank := maxf(1.0, float(st.get("max_tank_seconds", GameConfig.TANK_AIR_BASE_SECONDS)))
	var depth := float(st.get("depth_m", 0.0))
	var time_at_depth := o2 / (SurvivalModel.air_use_per_second_at_depth(depth) * maxf(0.1, float(st.get("air_multiplier", 1.0))))
	var air_amount := o2 if submerged else tank
	var air_capacity := max_o2 if submerged else max_tank
	var air_name := "O2" if submerged else "Bình"
	_o2_label.text = "%s %d%%" % [air_name, roundi(air_amount / air_capacity * 100.0)]
	if submerged:
		var oxygen_source := "Còn" if tank > 0.0 else "Nín thở"
		_o2_sec_label.text = "%s ~%d s" % [oxygen_source, ceili(time_at_depth)]
	else:
		_o2_sec_label.text = "%d/%d s" % [ceili(tank), roundi(max_tank)]
	_o2_bar.max_value = air_capacity
	_o2_bar.value = air_amount
	_depth_row.visible = submerged
	_depth_label.text = "Độ sâu %.1f m" % depth

	var hp := float(st.get("health_pct", 100.0))
	var th := float(st.get("thirst_pct", 84.0))
	var hu := float(st.get("hunger_pct", 88.0))
	_hp_label.text = "Máu %d" % roundi(hp)
	_hp_bar.value = hp
	_thirst_label.text = "Nước %d%%" % roundi(th)
	_thirst_bar.value = th
	_hunger_label.text = "Đói %d%%" % roundi(hu)
	_hunger_bar.value = hu
	var stamina := float(st.get("stamina_pct", 100.0))
	_stamina_bar.value = stamina
	_stamina_row.visible = stamina < 98.0
	var fed := bool(st.get("well_fed", false))
	var buff := float(st.get("stamina_buff_seconds", 0.0))
	_well_fed_label.visible = fed or buff > 0.0
	var buff_text := "Sức bền cá hun khói · %d s" % ceili(buff) if buff > 0.0 else ""
	_well_fed_label.text = "Đủ sức · %s" % buff_text if fed and buff > 0.0 else ("Đủ sức" if fed else buff_text)
	var bag_w := float(st.get("bag_weight", 0.0))
	var bag_max := float(st.get("bag_max_weight", 20.0))
	_weight_label.text = "Túi %.1f/%.1f kg" % [bag_w, bag_max]
	if bag_w >= bag_max * 0.95:
		_weight_label.text += " · TÚI ĐẦY — cất vào Rương đồ ở chòi [E]"
	elif bag_w >= bag_max * 0.85:
		_weight_label.text += " · sắp đầy, ghé Rương đồ ở chòi"
	_hp_label.modulate.a = 1.0 if hp < 65.0 else 0.78
	_thirst_label.modulate.a = 1.0 if th < 35.0 else 0.78
	_hunger_label.modulate.a = 1.0 if hu < 35.0 else 0.78
	_weight_label.visible = float(st.get("bag_weight", 0.0)) >= float(st.get("bag_max_weight", 20.0)) * 0.8

	var low_w := bool(st.get("low_water_guide", false))
	# Use a conservative ascent estimate to allow time to leave a wreck.
	var time_to_surface := depth / 2.6 * 1.3
	var critical_air := submerged and o2 / max_o2 < 0.25
	var critical_vitals := hp <= 25.0 or th <= 15.0 or hu <= 15.0
	_danger_level = 1.0 if critical_air or critical_vitals else 0.0
	if bool(st.get("pressure_risk", false)):
		_alert_panel.visible = true
		_alert_label.text = "▲ ÁP SUẤT CHẶN Ở 42 m · Trồi lên. Cần Đồ chịu áp suất sâu mới xuống tiếp."
	elif submerged and depth > GameConfig.DEPTH_WARN_METERS and not bool(st.get("has_deep_suit", false)):
		_alert_panel.visible = true
		_alert_label.text = "▲ Sắp tới vùng chặn 42 m · Chưa có Đồ chịu áp suất sâu thì không xuống sâu hơn được."
	elif submerged and (critical_air or time_at_depth <= maxf(22.0, time_to_surface + 12.0)):
		_alert_panel.visible = true
		if bool(st.get("in_cave", false)):
			_alert_label.text = "▲ O2 THẤP · Theo lối cũ về Tây, qua cửa hang rồi trồi lên [Space]."
		else:
			_alert_label.text = "▲ O2 THẤP · [Space] Trồi lên hoặc tới mốc Bọt khí O2 trên la bàn. Ra khỏi khoang trước khi trồi."
	elif hp <= 25.0 or hu <= 15.0 or (th <= 15.0 and not low_w):
		_alert_panel.visible = true
		if hp <= 25.0:
			_alert_label.text = "▲ Máu nguy cấp · Về nơi an toàn để hồi phục."
		elif th <= 15.0:
			_alert_label.text = "▲ Khát nguy cấp · Uống [4] hoặc tới suối."
		else:
			_alert_label.text = "▲ Đói nguy cấp · Ăn [3] hoặc nấu cá ở bếp."
	elif low_w:
		_alert_panel.visible = true
		_alert_label.text = "▲ Khát nước & hết nước trong túi — Tìm Suối nước ngọt (Tây Bắc đảo) hoặc Dừa!"
	elif not submerged and tank < float(st.get("max_tank_seconds", 120.0)) * 0.30:
		_alert_panel.visible = true
		_alert_label.text = "▲ Bình O2 thấp · Trồi lên chỉ hồi hơi. Nạp bình tại Trạm bơm khí tay (dựng [B], dùng [E]) hoặc cột bọt khí dưới nước."
	else:
		_alert_panel.visible = false
	_toast_panel.visible = _toast_timer > 0.0
	_position_notices()

	var food_id := String(st.get("food_icon", "icon_cooked_fish"))
	if food_id != _food_icon_id:
		_food_icon_id = food_id
		_food_icon.texture = DiveTheme.icon(food_id)
	var badges := [
		"",
		"F / Click" if slot == 1 else "",
		"x%d" % int(st.get("food_count", 0)),
		"x%d" % int(st.get("drink_count", 0)),
		"" if bool(st.get("has_cutter", false)) else "Khóa",
		"Bật" if b_active else "",
	]
	var tools: Dictionary = st.get("tool_gear", {})
	for key: int in GameConfig.TOOL_SLOTS:
		var available := tools.has(GameConfig.TOOL_SLOTS[key])
		_slot_panels[key].visible = available
		badges.append("")
	for i in _slot_panels.size():
		var is_sel := (slot == i) or (i == 5 and b_active)
		var sb := _slot_panels[i].get_theme_stylebox("panel") as StyleBoxFlat
		if sb != null:
			sb.border_color = Color("#FFB178") if is_sel else Color(0.24, 0.68, 0.66, 0.58)
			sb.set_border_width_all(2 if is_sel else 1)
			sb.border_width_bottom = 4 if is_sel else 1
			sb.bg_color = Color("#1B4E5E", 0.90) if is_sel else Color("#102C3A", 0.78)
		_slot_badges[i].text = badges[i]


func _load_hand_sheet(path: String) -> Dictionary:
	if not ResourceLoader.exists(path):
		return {}
	var sheet := load(path) as Texture2D
	var half_width := float(sheet.get_width()) * 0.5
	var regions := {}
	for index in 2:
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(half_width * index, 0, half_width, sheet.get_height())
		atlas.filter_clip = true
		regions["icon_axe" if index == 0 else "icon_pick"] = atlas
	return regions


func _build_centered_viewmodel() -> void:
	_vm_layer = CanvasLayer.new()
	_vm_layer.layer = 5
	add_child(_vm_layer)

	var vm_root := Control.new()
	vm_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vm_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vm_layer.add_child(vm_root)

	_vm_beam = _CenterBeamScatter.new()
	_vm_beam.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vm_beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vm_root.add_child(_vm_beam)

	_vm_sprite = TextureRect.new()
	_vm_sprite.texture = _tex_empty
	_vm_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vm_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_vm_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vm_held_tool = TextureRect.new()
	_vm_held_tool.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vm_held_tool.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_vm_held_tool.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vm_root.add_child(_vm_sprite)
	vm_root.add_child(_vm_held_tool)


func _build_compact_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.layer = 10
	add_child(_hud_layer)

	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.add_child(root)

	# 1. Top compass & objective pills
	var comp_p := _make_panel(Color("#102C3A"), Color(0.24, 0.68, 0.66, 0.60), 0.78)
	comp_p.anchor_left = 0.5
	comp_p.anchor_right = 0.5
	_compass_panel = comp_p
	comp_p.offset_left = -230
	comp_p.offset_right = 230
	comp_p.offset_top = 10
	comp_p.offset_bottom = 38
	root.add_child(comp_p)
	_compass_label = _make_label("Đông 090°", 14, Color("#F5EFE2"), true)
	_compass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var compass_rows := VBoxContainer.new()
	comp_p.add_child(compass_rows)
	compass_rows.add_child(_compass_label)
	_waypoint_label = _make_label("", 13, Color("#9CE6D8"), true)
	_waypoint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_waypoint_label.clip_text = true
	_waypoint_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_waypoint_label.hide()
	compass_rows.add_child(_waypoint_label)
	_look_hint = _make_panel(Color("#102C3A"), Color(0.24, 0.68, 0.66, 0.52), 0.78)
	_look_hint.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_look_hint.offset_left = -355
	_look_hint.offset_right = -18
	_look_hint.offset_top = 20
	_look_hint.hide()
	_look_hint_label = _make_label("Nhìn: giữ chuột phải kéo hoặc dùng phím mũi tên", 12, Color("#F5EFE2"), true)
	_look_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_look_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_look_hint.add_child(_look_hint_label)
	root.add_child(_look_hint)

	var obj_p := _make_panel(Color("#102C3A"), Color(0.24, 0.68, 0.66, 0.52), 0.72)
	_objective_panel = obj_p
	obj_p.offset_left = 22
	obj_p.offset_right = 320
	obj_p.offset_top = 20
	obj_p.offset_bottom = 52
	root.add_child(obj_p)
	_objective_label = _make_label("", 14, Color("#F5EFE2"), false)
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	obj_p.add_child(_objective_label)

	# Layout by content height, so wrapped notices never cover the controls.
	_notices = VBoxContainer.new()
	_notices.anchor_left = 0.5
	_notices.anchor_right = 0.5
	_notices.offset_left = -290
	_notices.offset_right = 290
	_notices.offset_top = 44
	_notices.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notices.add_theme_constant_override("separation", 6)
	root.add_child(_notices)
	_alert_panel = _make_panel(Color("#3D1E20"), Color("#E68B64"), 0.88)
	_alert_panel.hide()
	_notices.add_child(_alert_panel)
	_alert_label = _make_label("", 14, Color("#F8F2E4"), true)
	_alert_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_alert_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_alert_panel.add_child(_alert_label)

	_toast_panel = _make_panel(Color("#153D4D"), Color("#E68B64"), 0.88)
	_toast_panel.hide()
	_notices.add_child(_toast_panel)
	_toast_label = _make_label("", 14, Color("#F8F2E4"), true)
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_panel.add_child(_toast_label)

	# Build Mode Selection Bar neatly at upper region (keeps crosshair & centered hand 100% clear!)
	_build_panel = _make_panel(Color("#102C3A"), Color("#46B2AA"), 0.90)
	_build_panel.anchor_left = 0.5
	_build_panel.anchor_right = 0.5
	_build_panel.offset_left = -465
	_build_panel.offset_right = 465
	_build_panel.offset_top = 74
	_build_panel.offset_bottom = 152
	_build_panel.visible = false
	root.add_child(_build_panel)
	var bcol := VBoxContainer.new()
	bcol.add_theme_constant_override("separation", 5)
	_build_panel.add_child(bcol)
	_build_status_label = _make_label("Chọn mẫu công trình", 12, Color("#F8F2E4"), true)
	_build_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bcol.add_child(_build_status_label)
	var brow := GridContainer.new()
	brow.columns = 7
	brow.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	brow.add_theme_constant_override("h_separation", 4)
	brow.add_theme_constant_override("v_separation", 4)
	bcol.add_child(brow)
	for pid in GameConfig.BUILD_ORDER:
		var btn := DiveTheme.button(String(GameConfig.BUILD_PIECES[pid]["name"]))
		btn.custom_minimum_size = Vector2(65, 31)
		btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		btn.pressed.connect(func():
			if _diver != null and _diver.build_mode_active:
				_diver.select_build_piece(pid)
		)
		btn.add_theme_font_size_override("font_size", 12)
		brow.add_child(btn)
		_build_buttons.append(btn)
	_build_controls = _make_label("", 13, Color("#A7CEC8"), false)
	_build_controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bcol.add_child(_build_controls)

	# Center crosshair + Look-At Prompt beside crosshair
	var xhair := ColorRect.new()
	xhair.color = Color(0.97, 0.95, 0.90, 0.88)
	xhair.anchor_left = 0.5
	xhair.anchor_right = 0.5
	xhair.anchor_top = 0.5
	xhair.anchor_bottom = 0.5
	xhair.offset_left = -2
	xhair.offset_right = 2
	xhair.offset_top = -2
	xhair.offset_bottom = 2
	xhair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(xhair)

	_prompt_panel = _make_panel(Color("#102C3A"), Color("#E68B64"), 0.86)
	_prompt_panel.anchor_left = 0.5
	_prompt_panel.anchor_right = 0.5
	_prompt_panel.anchor_top = 0.5
	_prompt_panel.anchor_bottom = 0.5
	_prompt_panel.offset_left = -180
	_prompt_panel.offset_right = 180
	_prompt_panel.offset_top = 23
	_prompt_panel.offset_bottom = 60
	_prompt_panel.visible = false
	root.add_child(_prompt_panel)
	_prompt_label = _make_label("[E]", 14, Color("#F8F2E4"), true)
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var prompt_content := VBoxContainer.new()
	prompt_content.add_theme_constant_override("separation", 3)
	_prompt_panel.add_child(prompt_content)
	prompt_content.add_child(_prompt_label)
	_cut_bar = _make_bar(Color("#F4AA60"), 1.0, 5)
	_cut_bar.hide()
	prompt_content.add_child(_cut_bar)

	# Bottom-Left Compact Vitals Card
	_vitals_panel = _make_panel(Color("#102C3A"), Color(0.24, 0.68, 0.66, 0.60), 0.82)
	_vitals_panel.anchor_top = 1.0
	_vitals_panel.anchor_bottom = 1.0
	_vitals_panel.offset_left = 18
	_vitals_panel.offset_right = 228
	_vitals_panel.offset_top = -14
	_vitals_panel.offset_bottom = -14
	_vitals_panel.custom_minimum_size = Vector2(210, 0)
	_vitals_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(_vitals_panel)

	var vcol := VBoxContainer.new()
	vcol.add_theme_constant_override("separation", 4)
	_vitals_panel.add_child(vcol)

	_o2_section = VBoxContainer.new()
	_o2_section.add_theme_constant_override("separation", 3)
	var o2_row := HBoxContainer.new()
	o2_row.add_theme_constant_override("separation", 6)
	o2_row.add_child(_make_icon("res://assets/sprites/icon_o2.png", 26))
	_o2_label = _make_label("O2 100%", 24, Color("#F8F3E6"), true)
	_o2_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_o2_sec_label = _make_label("120s", 11, Color("#96EDE2"), true)
	o2_row.add_child(_o2_label)
	o2_row.add_child(_o2_sec_label)
	_o2_bar = _make_bar(Color("#46B2AA"), 148.0, 10)
	_depth_row = HBoxContainer.new()
	_depth_row.add_theme_constant_override("separation", 6)
	_depth_row.add_child(_make_icon("res://assets/sprites/icon_depth.png", 18))
	_depth_label = _make_label("Độ sâu 0.0 m", 15, Color("#96EDE2"), true)
	_depth_row.add_child(_depth_label)
	_o2_section.add_child(o2_row)
	_o2_section.add_child(_o2_bar)
	_o2_section.add_child(_depth_row)
	vcol.add_child(_o2_section)

	for row_spec in [
		["res://assets/sprites/icon_heart.png", Color("#E67A5B"), "hp"],
		["res://assets/sprites/icon_thirst.png", Color("#5CA8C9"), "thirst"],
		["res://assets/sprites/icon_hunger.png", Color("#D8A657"), "hunger"],
	]:
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 6)
		r.add_child(_make_icon(row_spec[0], 17))
		var lbl := _make_label("100", 13, Color("#F5EFE2"), row_spec[2] == "hp")
		r.add_child(lbl)
		var bar := _make_bar(row_spec[1], 100.0, 5)
		lbl.custom_minimum_size.x = 30
		bar.custom_minimum_size.y = 7
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(bar)
		vcol.add_child(r)
		if row_spec[2] == "hp":
			_hp_label = lbl
			_hp_bar = bar
		elif row_spec[2] == "thirst":
			_thirst_label = lbl
			_thirst_bar = bar
		else:
			_hunger_label = lbl
			_hunger_bar = bar

	_stamina_row = HBoxContainer.new()
	_stamina_row.add_theme_constant_override("separation", 6)
	_stamina_row.add_child(_make_label("Thể lực", 12, Color("#A9DB9E"), false))
	_stamina_bar = _make_bar(Color("#92D291"), 100.0, 4)
	_stamina_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stamina_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_stamina_row.add_child(_stamina_bar)
	_stamina_row.hide()
	vcol.add_child(_stamina_row)
	_well_fed_label = _make_label("Đủ sức", 11, Color("#A9DB9E"), false)
	_well_fed_label.hide()
	vcol.add_child(_well_fed_label)
	_weight_label = _make_label("Túi 0.0/20.0 kg", 11, Color("#E9DBC0"), false)
	vcol.add_child(_weight_label)

	# Bottom-Right Compact 6-Slot Hotbar (ample 140+ px space from centered hand!)
	_hotbar_root = HBoxContainer.new()
	_hotbar_root.anchor_left = 0.5
	_hotbar_root.anchor_right = 0.5
	_hotbar_root.anchor_top = 1.0
	_hotbar_root.anchor_bottom = 1.0
	_hotbar_root.offset_left = -189
	_hotbar_root.offset_right = 189
	_hotbar_root.alignment = BoxContainer.ALIGNMENT_CENTER
	_hotbar_root.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hotbar_root.offset_top = -80
	_hotbar_root.offset_bottom = -14
	_hotbar_root.add_theme_constant_override("separation", 4)
	_hotbar_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_hotbar_root)

	var slot_defs := [
		["1", "Tay", "res://assets/sprites/icon_hand.png"],
		["2", "F", "res://assets/sprites/icon_torch.png"],
		["3", "x0", "res://assets/sprites/icon_cooked_fish.png"],
		["4", "x0", "res://assets/sprites/icon_water.png"],
		["5", "Khóa", "res://assets/sprites/icon_cutter.png"],
		["6", "B", "res://assets/sprites/icon_build.png"],
		["7", "", "res://assets/sprites/icon_axe.svg"],
		["8", "", "res://assets/sprites/icon_pick.svg"],
		["9", "", "res://assets/sprites/icon_spear.svg"],
		["0", "", "res://assets/sprites/icon_knife.svg"],
	]
	for sd in slot_defs:
		var slot_p := _make_panel(Color("#102C3A"), Color(0.24, 0.68, 0.66, 0.58), 0.80)
		slot_p.custom_minimum_size = Vector2(59, 64)
		var sb := slot_p.get_theme_stylebox("panel") as StyleBoxFlat
		sb.content_margin_left = 4
		sb.content_margin_right = 4
		sb.content_margin_top = 3
		sb.content_margin_bottom = 3
		_hotbar_root.add_child(slot_p)

		var sc := VBoxContainer.new()
		sc.add_theme_constant_override("separation", 1)
		slot_p.add_child(sc)

		var top_line := HBoxContainer.new()
		sc.add_child(top_line)
		var kl := _make_label(sd[0], 10, Color("#E9DBC0"), true)
		kl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bl := _make_label(sd[1], 10, Color("#F5EFE2"), true)
		top_line.add_child(kl)
		top_line.add_child(bl)

		var ico := _make_icon(sd[2], 39)
		if sd[0] == "3":
			_food_icon = ico
		ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		sc.add_child(ico)
		_slot_panels.append(slot_p)
		_slot_badges.append(bl)

	_danger_edge = ColorRect.new()
	_danger_edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_danger_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var edge_shader := Shader.new()
	edge_shader.code = """
		shader_type canvas_item;
		void fragment() {
			vec2 edge = abs(UV * 2.0 - 1.0);
			float fade = smoothstep(0.67, 1.0, max(edge.x, edge.y));
			COLOR *= vec4(0.88, 0.25, 0.17, fade);
		}
	"""
	var edge_material := ShaderMaterial.new()
	edge_material.shader = edge_shader
	_danger_edge.material = edge_material
	_danger_edge.hide()
	root.add_child(_danger_edge)
	root.move_child(_danger_edge, 0)
	_build_pause_overlay(root)
	_build_title_overlay(root)
	_build_victory_overlay(root)
	_build_quest_board_overlay(root)
	root.move_child(_notices, -1)


func _build_pause_overlay(root: Control) -> void:
	_pause_backdrop = ColorRect.new()
	_pause_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_backdrop.color = Color(0.04, 0.14, 0.21, 0.58)
	_pause_backdrop.visible = false
	root.add_child(_pause_backdrop)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_backdrop.add_child(cc)
	var card := _make_panel(Color("#102C3A"), Color("#46B2AA"), 0.95)
	card.custom_minimum_size = Vector2(400, 0)
	cc.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 9)
	card.add_child(col)
	var title := _make_label("TẠM DỪNG — VỰC XANH", 16, Color("#F8F2E4"), true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	_pause_context = DiveTheme.label("", 15, DiveTheme.MIST)
	_pause_context.custom_minimum_size.x = 350.0
	_pause_context.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pause_context.hide()
	col.add_child(_pause_context)
	for bdef in [
		["Tiếp tục", func(): resume_requested.emit()],
		["Lưu tiến trình [F5]", func(): save_requested.emit()],
		["Bắt đầu ván mới", func(): new_game_requested.emit()],
		["Thoát", func(): quit_requested.emit()],
	]:
		var b := DiveTheme.button(bdef[0], bdef[0] == "Tiếp tục")
		b.pressed.connect(bdef[1])
		col.add_child(b)
	col.add_child(DiveTheme.label("Cài đặt", 16, DiveTheme.SEA))
	_add_setting_slider(col, "Âm lượng", 0.0, 100.0, AudioServer.get_bus_volume_linear(0) * 100.0,
		func(value: float): AudioServer.set_bus_volume_linear(0, value / 100.0))
	_add_setting_slider(col, "Độ nhạy chuột", 25.0, 250.0, 100.0,
		func(value: float):
			if _diver:
				_diver.mouse_sensitivity = 0.0022 * value / 100.0)
	var bob := CheckButton.new()
	bob.text = "Lắc camera khi di chuyển"
	bob.button_pressed = true
	bob.add_theme_font_override("font", _font_reg)
	bob.toggled.connect(func(enabled: bool):
		if _diver:
			_diver.vm_bob_enabled = enabled)
	col.add_child(bob)


func _add_setting_slider(parent: VBoxContainer, label: String, minimum: float, maximum: float, value: float, apply: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var title := DiveTheme.label(label)
	title.custom_minimum_size.x = 130.0
	row.add_child(title)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.value = value
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(slider)
	var number := DiveTheme.label("%d%%" % roundi(value), 14, DiveTheme.MIST)
	number.custom_minimum_size.x = 50.0
	row.add_child(number)
	slider.value_changed.connect(func(setting: float):
		number.text = "%d%%" % roundi(setting)
		apply.call(setting))
	parent.add_child(row)


func _build_title_overlay(root: Control) -> void:
	_title_backdrop = ColorRect.new()
	_title_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title_backdrop.color = DiveTheme.INK
	_title_backdrop.visible = false
	root.add_child(_title_backdrop)

	var art := TextureRect.new()
	art.texture = preload("res://assets/art/lagoon.webp")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title_backdrop.add_child(art)
	var veil := TextureRect.new()
	var ramp := GradientTexture2D.new()
	ramp.gradient = Gradient.new()
	ramp.gradient.offsets = PackedFloat32Array([0.0, 0.24, 0.57])
	ramp.gradient.colors = PackedColorArray([Color("#042238df"), Color("#04283ba6"), Color("#03234500")])
	veil.texture = ramp
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.add_child(veil)

	var col := VBoxContainer.new()
	col.anchor_left = 0.072
	col.anchor_right = 0.072
	col.anchor_top = 0.5
	col.anchor_bottom = 0.5
	col.grow_vertical = Control.GROW_DIRECTION_BOTH
	col.add_theme_constant_override("separation", 12)
	_title_backdrop.add_child(col)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 14)
	heading.add_child(_make_icon("icon_compass", 38))
	heading.add_child(_make_label("S I N H   T Ồ N    /    Q U Ầ N   Đ Ả O", 14, Color("#9DF7E3"), true))
	col.add_child(heading)
	var title := _make_label("VỰC XANH", 76, Color("#FFF5DA"), true)
	title.add_theme_color_override("font_shadow_color", Color("#01243B80"))
	title.add_theme_constant_override("shadow_offset_y", 5)
	col.add_child(title)
	var sub := _make_label("Dựng trại trên đảo. Lặn tìm lõi tín hiệu.", 18, DiveTheme.SHELL, false)
	sub.custom_minimum_size.y = 52
	col.add_child(sub)
	_continue_btn = DiveTheme.button("Tiếp tục hành trình", true)
	_continue_btn.pressed.connect(func(): continue_game_requested.emit())
	col.add_child(_continue_btn)
	_new_btn = DiveTheme.button("Chơi mới")
	_new_btn.pressed.connect(func(): new_game_requested.emit())
	col.add_child(_new_btn)
	for button in [_continue_btn, _new_btn]:
		button.custom_minimum_size = Vector2(272, 52)
		button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		button.add_theme_font_size_override("font_size", 18)
		button.add_theme_font_override("font", _font_bold)
	var guide := _make_label("WASD   Di chuyển      E   Tương tác      Tab   Túi đồ", 14, DiveTheme.SHELL, false)
	guide.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	guide.custom_minimum_size.y = 46
	col.add_child(guide)
	_title_error = _make_label("", 15, Color("#FFD1A4"), true)
	_title_error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_error.custom_minimum_size.x = 380
	_title_error.hide()
	col.add_child(_title_error)


func _build_victory_overlay(root: Control) -> void:
	_victory_backdrop = ColorRect.new()
	_victory_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_victory_backdrop.color = Color(0.04, 0.14, 0.21, 0.62)
	_victory_backdrop.visible = false
	root.add_child(_victory_backdrop)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_victory_backdrop.add_child(cc)
	var card := _make_panel(Color("#102C3A"), Color("#76F2D4"), 0.96)
	card.custom_minimum_size = Vector2(440, 0)
	cc.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	card.add_child(col)
	var t := _make_label("TRẠM PHÁT TÍN HIỆU ĐÃ HOẠT ĐỘNG!", 17, Color("#96EDE2"), true)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(t)
	var msg := _make_label("Bạn đã xây dựng căn cứ, chế tạo Máy cắt, thu hồi Lõi tín hiệu từ Hang Ngầm và khôi phục liên lạc đảo!\nChơi tự do: săn cá mập rạn bằng Lao săn gia cố, khai thác Titan chế Đai lặn ổn định, mở rộng căn cứ và khám phá Đảo Bụi Sim, Bãi Đá Nam.", 12, Color("#F8F2E4"), false)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(msg)
	var cb := DiveTheme.button("Tiếp tục chơi & xây dựng", true)
	cb.pressed.connect(func():
		_victory_backdrop.visible = false
		if _diver != null:
			_diver.set_modal_open(false)
	)
	col.add_child(cb)


func show_quest_board() -> void:
	_quest_board_backdrop.show()
	_toast_timer = 0.0
	_toast_panel.hide()
	_diver.set_modal_open(true)


func dismiss_quest_board() -> void:
	if not _quest_board_backdrop.visible:
		return
	_quest_board_backdrop.hide()
	_diver.arm_look_grace()
	_diver.set_modal_open(false)
	show_toast("Rương đồ cạnh chòi [E] · [Tab] Túi đồ · [B] Xây dựng · WASD Di chuyển", 6.0)


func _input(event: InputEvent) -> void:
	if _quest_board_backdrop == null or not _quest_board_backdrop.visible:
		return
	# Receive the press before the full-screen Control consumes it. Request
	# pointer lock in the same user gesture and never use it to attack.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		dismiss_quest_board()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		dismiss_quest_board()
		if event.keycode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()


func _build_quest_board_overlay(root: Control) -> void:
	_quest_board_backdrop = ColorRect.new()
	_quest_board_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_quest_board_backdrop.color = Color(0.04, 0.14, 0.21, 0.66)
	_quest_board_backdrop.visible = false
	root.add_child(_quest_board_backdrop)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_quest_board_backdrop.add_child(cc)
	var card := _make_panel(Color("#102C3A"), Color("#FFE39F"), 0.97)
	card.custom_minimum_size = Vector2(620, 0)
	cc.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	card.add_child(col)
	var msg := _make_label(QuestModel.board_text(), 14, Color("#F8F2E4"), false)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(msg)
	var cb := DiveTheme.button("Bắt đầu dựng trại  [Enter]", true)
	cb.pressed.connect(dismiss_quest_board)
	col.add_child(cb)


func _make_panel(bg: Color, border: Color, alpha: float) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(bg.r, bg.g, bg.b, alpha)
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


func _make_label(txt: String, sz: int, col: Color, is_bold: bool) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	if is_bold and _font_bold != null:
		l.add_theme_font_override("font", _font_bold)
	elif _font_reg != null:
		l.add_theme_font_override("font", _font_reg)
	return l


func _make_icon(res_path: String, px: int) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = DiveTheme.icon(res_path.get_file().get_basename())
	tr.custom_minimum_size = Vector2(px, px)
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	return tr


func _make_bar(fill_col: Color, max_val: float, height_px: int) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.show_percentage = false
	pb.max_value = max_val
	pb.value = max_val
	pb.custom_minimum_size = Vector2(0, height_px)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.05, 0.12, 0.17, 0.85)
	bg.set_corner_radius_all(4)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill_col
	fg.set_corner_radius_all(4)
	pb.add_theme_stylebox_override("background", bg)
	pb.add_theme_stylebox_override("fill", fg)
	return pb


func _cardinal_vi(deg: float) -> String:
	if deg >= 337.5 or deg < 22.5:
		return "Bắc"
	if deg < 67.5:
		return "Đông Bắc"
	if deg < 112.5:
		return "Đông"
	if deg < 157.5:
		return "Đông Nam"
	if deg < 202.5:
		return "Nam"
	if deg < 247.5:
		return "Tây Nam"
	if deg < 292.5:
		return "Tây"
	return "Tây Bắc"


class _CenterBeamScatter extends Control:
	var active: bool = false
	var submerged: bool = false
	var lens_pos: Vector2 = Vector2.ZERO
	var target_pos: Vector2 = Vector2(640, 360)

	func _draw() -> void:
		if not active:
			return
		var d := target_pos - lens_pos
		var dist := d.length()
		if dist < 24.0:
			return
		var fwd := d / dist
		var perp := Vector2(-fwd.y, fwd.x)
		for i in 14:
			var frac := float(i + 1) / 14.0
			draw_circle(lens_pos, lerpf(52.0, 12.0, frac), Color(1.0, 0.96, 0.76, pow(frac, 2.2) * (0.018 if submerged else 0.010)))
		var base_a := 0.14 if submerged else 0.06
		for layer in [[0.84, 0.90, 0.30], [0.52, 0.56, 0.54]]:
			var reach := dist * float(layer[0])
			var spread := reach * 0.28 * float(layer[1])
			var tip := lens_pos + fwd * reach
			var near_c := Color(1.0, 0.96, 0.78, base_a * float(layer[2]))
			var far_c := Color(0.86, 0.98, 0.90, 0.0)
			draw_polygon(PackedVector2Array([
				lens_pos - perp * 11.0,
				lens_pos + perp * 11.0,
				tip + perp * spread,
				tip - perp * spread,
			]), PackedColorArray([near_c, near_c, far_c, far_c]))
