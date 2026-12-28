class_name InventoryCraftPanel
extends Control

signal close_requested

const TITLES := {"bag": "Túi đồ", "chest": "Rương đồ — cất & lấy đồ", "campfire": "Bếp lửa", "workbench": "Bàn chế tạo", "research": "Nghiên cứu", "raft": "Khoang bè", "recovery": "Túi thu hồi", "journal": "Nhật ký"}
const BENEFITS := {
	"cook_fish": "Nấu cá tươi thành bữa ăn dùng cho chuyến lặn.",
	"boil_coconut": "Lọc dừa thành nước sạch để mang theo.",
	"craft_dive_cutter": "Mở cửa khoang tàu đắm. Trang bị bằng phím 5.",
	"craft_tank_mk2": "Tăng dung tích bình khí từ 120 lên 220 giây.",
	"craft_dive_fins": "Tăng tốc độ bơi thường 28% và bơi nhanh 22%.",
	"craft_cargo_pack": "Tăng tải trọng từ 20 lên 32 kg.",
	"craft_torch_mk2": "Tăng tầm chiếu sáng từ 26 lên 36 m.",
}

# Dot 10: real drag-and-drop between bag and chest columns (Nam asked to
# drag items across), while a plain click still transfers the whole stack.
class StorageItemButton:
	extends Button
	var panel_ref: Variant
	var slot_index := -1
	var from_chest := false
	var _press_pos := Vector2.ZERO
	var _mouse_down := false
	var _drag_started := false

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index != MOUSE_BUTTON_LEFT:
				return
			if mb.pressed:
				_mouse_down = true
				_drag_started = false
				_press_pos = mb.position
			else:
				if _mouse_down and not _drag_started and panel_ref != null:
					panel_ref._storage_item_clicked(from_chest, slot_index)
				_mouse_down = false
		elif event is InputEventMouseMotion and _mouse_down and not _drag_started:
			if (event as InputEventMouseMotion).position.distance_to(_press_pos) > 8.0:
				_drag_started = true
				if panel_ref != null:
					panel_ref._begin_storage_drag(self)
		elif event.is_action_pressed("ui_accept") and panel_ref != null:
			panel_ref._storage_item_clicked(from_chest, slot_index)
			accept_event()

	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		return panel_ref != null and panel_ref._can_drop_storage(data, from_chest)

	func _drop_data(_at_position: Vector2, data: Variant) -> void:
		if panel_ref != null:
			panel_ref._drop_storage(data, from_chest)


class DropPanel:
	extends PanelContainer
	var panel_ref: Variant
	var target_in_chest := false

	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		var ok: bool = panel_ref != null and panel_ref._can_drop_storage(data, target_in_chest)
		if panel_ref != null:
			panel_ref._highlight_drop_panel(self if ok else null)
		return ok

	func _drop_data(_at_position: Vector2, data: Variant) -> void:
		if panel_ref != null:
			panel_ref._drop_storage(data, target_in_chest)


var _diver: FirstPersonDiver
var _active_tab: String = "bag"
var _selected_slot := -1
var _selected_chest := false
var _selected_recipe := ""
var _selected_document := ""
var _tabs: Dictionary = {}
var _weight: Label
var _list: VBoxContainer
var _detail: VBoxContainer
var _feedback: Label
var _title: Label
var _station_tip: Label
var _drop_panels: Array = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hide()
	_build_ui()


func bind_diver(diver: FirstPersonDiver) -> void:
	_diver = diver


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("toggle_journal"):
		get_viewport().set_input_as_handled()
		if _active_tab == "journal":
			close_panel()
		else:
			_select_tab("journal")
	elif event.is_action_pressed("pause_game") or event.is_action_pressed("toggle_bag"):
		get_viewport().set_input_as_handled()
		close_panel()


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		_highlight_drop_panel(null)


func _button(label: String, primary: bool = false) -> Button:
	var button := DiveTheme.button(label, primary)
	button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	return button


func open_tab(tab_id: String) -> void:
	if not TITLES.has(tab_id):
		return
	_select_tab(tab_id)
	show()
	refresh()
	(_tabs.get(tab_id, _tabs["bag"]) as Button).grab_focus()


func close_panel() -> void:
	hide()
	close_requested.emit()


func refresh() -> void:
	if not visible or _diver == null:
		return
	_title.text = TITLES[_active_tab]
	_weight.text = "%.1f / %.1f kg" % [_diver.bag.get_total_weight_kg(), _diver.bag.max_weight_kg]
	for key: String in _tabs:
		var tab := _tabs[key] as Button
		tab.self_modulate = DiveTheme.SEA if key == _active_tab else Color.WHITE
		tab.tooltip_text = "Xem trước" if not _diver.near_station(key) else ""
	_station_tip.visible = not _diver.near_station(_active_tab)
	_station_tip.text = "Chỉ xem · %s" % _diver.station_reason(_active_tab) if _station_tip.visible else ""
	_clear(_list)
	_clear(_detail)
	if _active_tab == "journal":
		_show_journal()
	elif _active_tab in ["bag", "chest", "raft", "recovery"]:
		if _active_tab == "bag":
			_show_items(_diver.bag, false)
			_list.add_child(DiveTheme.label("Chế tạo trong túi", 14, DiveTheme.MIST))
			_show_recipes()
			if _selected_recipe.is_empty():
				_show_item_detail()
			else:
				_show_recipe_detail()
		elif _diver.near_station(_active_tab):
			_show_storage_columns()
			_show_storage_detail()
		else:
			_list.add_child(_wrapped("Chưa cất/lấy được: %s" % _diver.station_reason(_active_tab)))
			_show_items(_diver.bag, false)
			_show_item_detail()
	else:
		_show_recipes()
		_show_recipe_detail()


func _select_tab(tab: String) -> void:
	_active_tab = tab
	_selected_slot = -1
	_selected_recipe = ""
	_selected_document = ""
	_feedback.text = ""
	refresh()


func _show_items(box: InventoryContainer, in_chest: bool) -> void:
	_list.add_child(DiveTheme.label("Trong kho (%d ô)" % box.max_slots if in_chest else "Trong túi", 14, DiveTheme.MIST))
	var occupied := 0
	for index in box.slots.size():
		var entry: Dictionary = box.slots[index]
		if entry.is_empty():
			continue
		occupied += 1
		var spec: Dictionary = GameConfig.ITEMS[entry["item_id"]]
		var button := _button("%s   ×%d" % [spec["name"], entry["qty"]], index == _selected_slot and in_chest == _selected_chest)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.icon = DiveTheme.icon(spec["icon"])
		button.add_theme_constant_override("icon_max_width", 25)
		button.pressed.connect(func():
			_selected_recipe = ""
			_selected_slot = index
			_selected_chest = in_chest
			_feedback.text = ""
			refresh()
			_focus_detail()
		)
		_list.add_child(button)
	if occupied == 0:
		_list.add_child(DiveTheme.label("Trống", 14, DiveTheme.MIST))


# Dot 8: storage is two columns and one click moves the whole stack, so a
# first-time player never has to select an item then hunt for a transfer
# button in the detail column (Nam could not work out how to store items).
func _show_storage_columns() -> void:
	var store_name := "Khoang bè" if _active_tab == "raft" else ("Túi thu hồi" if _active_tab == "recovery" else "Rương đồ")
	var recovery := _active_tab == "recovery"
	var hint := "KÉO một món giữa TÚI ĐỒ và %s, hoặc bấm để chuyển cả chồng." % store_name.to_upper()
	if recovery:
		hint = "Kéo từ TÚI THU HỒI sang TÚI ĐỒ hoặc bấm để lấy cả chồng."
	_list.add_child(_wrapped(hint + " Giữ Shift và bấm để chuyển 1 món."))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	_list.add_child(actions)
	if _active_tab != "recovery":
		var store_all := _button("Cất tất cả vào %s →" % store_name, true)
		store_all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		store_all.pressed.connect(func(): _show_result(_diver.transfer_all(_active_tab, false), "Đã cất tất cả đồ trong túi vào %s." % store_name))
		actions.add_child(store_all)
	var take_all := _button("← Lấy tất cả về túi", true)
	take_all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	take_all.pressed.connect(func(): _show_result(_diver.transfer_all(_active_tab, true), "Đã lấy đồ từ %s về túi (vừa sức chứa)." % store_name))
	actions.add_child(take_all)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 12)
	_list.add_child(columns)
	_drop_panels.clear()
	_storage_column(columns, _diver.bag, false, "TÚI ĐỒ" if recovery else "TÚI ĐỒ   → CẤT")
	_storage_column(columns, _diver.storage_for(_active_tab), true, "%s   ← LẤY" % store_name.to_upper())


func _storage_column(parent: HBoxContainer, box: InventoryContainer, in_chest: bool, heading: String) -> void:
	var drop := DropPanel.new()
	drop.panel_ref = self
	drop.target_in_chest = in_chest
	drop.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	drop.size_flags_vertical = Control.SIZE_EXPAND_FILL
	drop.add_theme_stylebox_override("panel", DiveTheme.panel(Color("#102E3D"), Color("#355760"), 12))
	parent.add_child(drop)
	_drop_panels.append(drop)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 5)
	drop.add_child(column)
	column.add_child(DiveTheme.label(heading, 14, DiveTheme.SEA))
	var occupied := 0
	for index in box.slots.size():
		var entry: Dictionary = box.slots[index]
		if entry.is_empty():
			continue
		occupied += 1
		var spec: Dictionary = GameConfig.ITEMS[entry["item_id"]]
		var arrow := "← " if in_chest else "→ "
		if not in_chest and _active_tab == "recovery":
			column.add_child(_wrapped("%s   ×%d" % [spec["name"], entry["qty"]]))
			continue
		var button := StorageItemButton.new()
		button.add_theme_font_override("font", load(DiveTheme.UI_FONT))
		button.add_theme_font_size_override("font_size", 14)
		button.clip_text = true
		button.custom_minimum_size.y = 35
		button.panel_ref = self
		button.slot_index = index
		button.from_chest = in_chest
		button.text = "%s%s   ×%d" % [arrow, spec["name"], entry["qty"]]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.icon = DiveTheme.icon(spec["icon"])
		button.add_theme_constant_override("icon_max_width", 25)
		button.tooltip_text = "%s · Bấm chuyển cả chồng · Shift + bấm chuyển 1 món" % spec["name"]
		column.add_child(button)
	if occupied == 0:
		column.add_child(DiveTheme.label("Trống", 14, DiveTheme.MIST))


func _storage_item_clicked(from_chest: bool, slot_index: int) -> void:
	var amount := 1 if Input.is_key_pressed(KEY_SHIFT) else -1
	var result := _diver.transfer_storage(_active_tab, from_chest, slot_index, amount)
	_show_result(result, result["reason"])


func _begin_storage_drag(button: StorageItemButton) -> void:
	var box := _diver.storage_for(_active_tab) if button.from_chest else _diver.bag
	if button.slot_index < 0 or button.slot_index >= box.slots.size() or box.slots[button.slot_index].is_empty():
		return
	var entry: Dictionary = box.slots[button.slot_index]
	var spec: Dictionary = GameConfig.ITEMS[entry["item_id"]]
	var data := {"type": "storage_item", "station": _active_tab, "from_chest": button.from_chest, "slot_index": button.slot_index, "item_id": entry["item_id"], "qty": entry["qty"]}
	var preview := HBoxContainer.new()
	var icon := TextureRect.new()
	icon.texture = DiveTheme.icon(spec["icon"])
	icon.custom_minimum_size = Vector2(36, 36)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.add_child(icon)
	preview.add_child(DiveTheme.label("%s ×%d" % [spec["name"], entry["qty"]], 16, DiveTheme.SEA))
	preview.modulate = Color(1, 1, 1, 0.9)
	button.force_drag(data, preview)


func _can_drop_storage(data: Variant, target_in_chest: bool) -> bool:
	if not (data is Dictionary):
		return false
	var d := data as Dictionary
	if not visible or _active_tab not in ["chest", "raft", "recovery"] or _diver == null or not _diver.near_station(_active_tab):
		return false
	if d.get("type") != "storage_item" or d.get("station", _active_tab) != _active_tab or d.get("from_chest") != (not target_in_chest):
		return false
	if target_in_chest and _active_tab == "recovery":
		return false
	var slot := int(d.get("slot_index", -1))
	var source := _diver.bag if target_in_chest else _diver.storage_for(_active_tab)
	if slot < 0 or slot >= source.slots.size() or source.slots[slot].is_empty():
		return false
	var entry := source.slots[slot]
	return entry["item_id"] == d.get("item_id") and entry["qty"] == d.get("qty")


func _drop_storage(data: Variant, target_in_chest: bool) -> bool:
	_highlight_drop_panel(null)
	if not _can_drop_storage(data, target_in_chest):
		return false
	var d := data as Dictionary
	var from_chest := bool(d["from_chest"])
	var result := _diver.transfer_storage(_active_tab, from_chest, int(d["slot_index"]), -1)
	_show_result(result, result["reason"])
	return result["ok"]


func _highlight_drop_panel(active: Variant) -> void:
	for drop in _drop_panels:
		if is_instance_valid(drop):
			var is_active: bool = drop == active
			(drop as PanelContainer).add_theme_stylebox_override("panel", DiveTheme.panel(Color("#17473F") if is_active else Color("#102E3D"), DiveTheme.SEA if is_active else Color("#355760"), 12))


func _show_storage_detail() -> void:
	match _active_tab:
		"recovery":
			_detail.add_child(DiveTheme.label("Lấy lại đồ", 20))
			_detail.add_child(_wrapped("Túi thu hồi chỉ cho lấy đồ. Vật phẩm còn lại vẫn ở đây nếu bạn đóng túi. Khi lấy hết đồ, phao sẽ biến mất."))
		"raft":
			_detail.add_child(DiveTheme.label("Khoang bè", 20))
			_detail.add_child(_wrapped("Khoang có 8 ô riêng. Lõi tín hiệu phải ở trong túi để mang về đảo."))
		_:
			_detail.add_child(DiveTheme.label("Cách cất đồ", 20))
			_detail.add_child(_wrapped("Đứng trong vòng 3,5 m quanh rương rồi bấm [E]. Kéo sang phải để cất, kéo sang trái để lấy."))
	_detail.add_child(_wrapped("Nếu túi quá nặng để lấy cả chồng, giữ Shift và bấm vào món cần lấy."))
	_detail.add_child(_wrapped("Đóng bằng [Tab] hoặc [Esc]."))


func _show_item_detail() -> void:
	var box := _diver.storage_for(_active_tab) if _selected_chest else _diver.bag
	if _selected_slot < 0 or _selected_slot >= box.slots.size() or box.slots[_selected_slot].is_empty():
		_detail.add_child(_wrapped("Chọn một món để xem khối lượng và thao tác có thể dùng."))
		return
	var entry: Dictionary = box.slots[_selected_slot]
	var item: Dictionary = GameConfig.ITEMS[entry["item_id"]]
	_detail.add_child(DiveTheme.label(item["name"], 22))
	_add_preview(DiveTheme.icon(item["icon"]))
	_detail.add_child(DiveTheme.label("%.2f kg mỗi món · %d món" % [item["weight_kg"], entry["qty"]], 14, DiveTheme.MIST))
	var hunger := float(item.get("hunger", 0.0))
	var thirst := float(item.get("thirst", 0.0))
	var health := float(item.get("health", 0.0))
	var buff := float(item.get("stamina_buff", 0.0))
	if maxf(maxf(hunger, thirst), maxf(health, buff)) > 0.0:
		if hunger > 0.0 or thirst > 0.0:
			_detail.add_child(_wrapped("Hồi %.0f điểm đói và %.0f điểm khát." % [hunger, thirst]))
		if health > 0.0:
			_detail.add_child(_wrapped("Hồi %.0f máu · Dùng nhanh [H]." % health))
		if buff > 0.0:
			_detail.add_child(_wrapped("Giảm 15%% tiêu hao thể lực trong %.0f giây." % buff))
		if not _selected_chest and _diver.near_station(_active_tab):
			_action("Dùng một món", func(): _show_result(_diver.use_bag_slot(_selected_slot), "Đã dùng một món."))
	elif item.get("quest_protected", false):
		_detail.add_child(_wrapped("Vật phẩm nhiệm vụ. Xem mục tiêu trên HUD để biết bước tiếp theo."))
	elif item.get("kind") == "raw":
		_detail.add_child(_wrapped("Mang tới Bếp lửa để nướng chín."))
	else:
		_detail.add_child(_wrapped("Nguyên liệu xây dựng hoặc chế tạo."))
	if int(entry["qty"]) > 1 and _diver.near_station(_active_tab):
		_action("Chia đôi chồng", func():
			_show_result({"ok": box.split_slot(_selected_slot), "reason": "Cần một ô trống để chia chồng."}, "Đã chia đôi chồng."))


func _show_recipes() -> void:
	for id: String in GameConfig.RECIPES:
		var recipe: Dictionary = GameConfig.RECIPES[id]
		if recipe["station"] != _active_tab and recipe.get("alternate_station") != _active_tab:
			continue
		var button := _button("Cấp %d · %s" % [recipe.get("tier", 2), recipe["name"]], id == _selected_recipe)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.icon = DiveTheme.icon(recipe["icon"])
		button.add_theme_constant_override("icon_max_width", 25)
		button.pressed.connect(func():
			_selected_recipe = id
			_feedback.text = ""
			refresh()
			_focus_detail()
		)
		_list.add_child(button)


func _show_recipe_detail() -> void:
	if _selected_recipe.is_empty():
		_detail.add_child(_wrapped("Chọn công thức để xem công dụng và nguyên liệu còn thiếu."))
		return
	var recipe: Dictionary = GameConfig.RECIPES[_selected_recipe]
	_detail.add_child(DiveTheme.label(recipe["name"], 22))
	_add_preview(DiveTheme.icon(recipe["icon"]))
	_detail.add_child(_wrapped(String(recipe.get("benefit", BENEFITS.get(_selected_recipe, "")))))
	var reason := _diver.recipe_lock_reason(recipe, _active_tab)
	if not reason.is_empty():
		_detail.add_child(_wrapped(reason))
	var nearby_storage := _diver.crafting_storage(_active_tab)
	_detail.add_child(DiveTheme.label("Nguyên liệu trong túi và rương gần đây" if nearby_storage else "Nguyên liệu trong túi", 14, DiveTheme.MIST))
	var ready := true
	for id: String in recipe["ingredients"]:
		var have := InventoryContainer.count_combined(id, _diver.bag, nearby_storage)
		var need := int(recipe["ingredients"][id])
		var enough := have >= need
		ready = ready and enough
		var label := "%s   %d / %d%s" % [GameConfig.ITEMS[id]["name"], have, need, "" if enough else "   ·   Thiếu"]
		_detail.add_child(DiveTheme.label(label, 15, DiveTheme.SEA if enough else DiveTheme.CORAL))
		if id == "rubber" and not enough and not _diver.world_ref.legacy_route:
			_detail.add_child(_wrapped("Tìm cao su ở thuyền cứu hộ và Rạn Ngoài. Dùng Rìu [7] phá thùng xác thuyền trên Đảo Đông Bắc để lấy thêm."))
	var owned: bool = recipe["kind"] == "gear" and _diver.unlocked_gear.has(recipe.get("gear_id", ""))
	var button := _action("Đã sở hữu" if owned else "Chế tạo", func():
		_show_result(_diver.craft_recipe(_selected_recipe, _active_tab), "Đã chế tạo %s." % recipe["name"]))
	button.disabled = owned or not ready or not reason.is_empty() or not _diver.near_station(_active_tab)


func _add_preview(texture: Texture2D) -> void:
	var image := TextureRect.new()
	image.texture = texture
	image.custom_minimum_size = Vector2(68, 68)
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_detail.add_child(image)


func _action(text: String, callback: Callable) -> Button:
	var button := _button(text, true)
	button.pressed.connect(callback)
	_detail.add_child(button)
	return button


func _show_result(result: Dictionary, success: String) -> void:
	var ok := bool(result.get("ok", false))
	if ok and result.get("partial", false):
		success = "Đã chuyển %d chồng. Còn món chưa chuyển được." % result["moved"]
	_feedback.text = success if ok else String(result.get("reason", "Không thể thực hiện thao tác này."))
	_feedback.add_theme_color_override("font_color", DiveTheme.SEA if ok else DiveTheme.CORAL)
	refresh()
	_focus_detail()


func _focus_detail() -> void:
	for child in _detail.get_children():
		if child is Button and not child.disabled:
			child.grab_focus()
			return
	(_tabs.get(_active_tab, _tabs["bag"]) as Button).grab_focus()


func _clear(container: Control) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


func _wrapped(text: String) -> Label:
	var label := DiveTheme.label(text, 15, DiveTheme.MIST)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _build_ui() -> void:
	var veil := ColorRect.new()
	veil.color = Color("#081C29", 0.68)
	add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	veil.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(840, 494)
	panel.add_theme_stylebox_override("panel", DiveTheme.panel(DiveTheme.INK, Color("#4A766F"), 20))
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	column.add_child(header)
	_title = DiveTheme.label("Túi đồ", 28)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title)
	_weight = DiveTheme.label("", 15, DiveTheme.MIST)
	header.add_child(_weight)
	var close := _button("Đóng  [Tab / Esc]")
	close.pressed.connect(close_panel)
	header.add_child(close)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	column.add_child(tabs)
	for id: String in ["bag", "chest", "campfire", "workbench", "research", "raft", "journal"]:
		var button := _button(TITLES[id])
		button.pressed.connect(func(): _select_tab(id))
		tabs.add_child(button)
		_tabs[id] = button
	_station_tip = _wrapped("")
	column.add_child(_station_tip)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	column.add_child(body)
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 5)
	scroll.add_child(_list)
	var details := PanelContainer.new()
	details.custom_minimum_size.x = 345
	details.add_theme_stylebox_override("panel", DiveTheme.panel(Color("#173845"), Color("#355760"), 16))
	body.add_child(details)
	var detail_scroll := ScrollContainer.new()
	detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	detail_scroll.follow_focus = true
	details.add_child(detail_scroll)
	_detail = VBoxContainer.new()
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail.add_theme_constant_override("separation", 8)
	detail_scroll.add_child(_detail)
	_feedback = _wrapped("")
	_feedback.custom_minimum_size.y = 22
	column.add_child(_feedback)


const JOURNAL_DOCUMENTS := {
	"coastal_wreck_chart": ["Hải đồ thuyền trưởng", "Ngọn đèn ở Vịnh Trú Ẩn từng dẫn tàu qua đầm phá. Từ cầu tàu, lái về đông bắc để tìm bãi xác thuyền và nhật ký đoàn khảo sát. Đảo Đá Nam ở hướng nam giữ bản vẽ của đài quan trắc. Đóng bè tại Bàn chế tạo để chở thiết bị và lương thực giữa các đảo."],
	"survey_journal": ["Nhật ký Đảo Đông Bắc", "Chúng tôi thấy tàu hàng nằm đông nam Rạn Ngoài, ở độ sâu xấp xỉ 33 m. Cửa khoang phía nam bị hàn chặt. Rìu đá mở thùng xác thuyền trên đảo để lấy sắt, gỗ cứng và cao su. Thùng xuất hiện lại sau 3 phút. Đồng và thạch anh ở rạn. Đầu bắc có chốt thoát mở từ bên trong."],
	"observatory_blueprint": ["Bản vẽ Đài quan trắc", "Ba chi tiết còn đọc được là chân vịt lặn nhanh, bình khí lớn và balo mở rộng. Có thể chế cả ba tại Bàn chế tạo. Nạp đầy bình ở Trạm bơm khí tay trước khi đi xa và mang theo đèn lặn."],
	"pressure_blueprint": ["Bản vẽ chịu áp suất", "Dùng Linh kiện tàu, Pin kín nước và Cao su ở Bàn nghiên cứu để ghép bộ đồ chịu áp suất. Mặc bộ đồ trước khi xuống dưới 42 m. Lặn xuống 50 m ngoài cửa Tây. Đặt phao [G] rồi bơi về Đông theo nhánh phải. Ra ngoài trần hang trước khi trồi lên."],
	"cave_survey_note": ["Ghi chép cuối cùng", "Lõi tín hiệu nằm trên bệ cuối nhánh phải. Nhánh trái vẫn còn quặng và tinh thể. Bọt khí ở giao lộ chỉ đủ giúp một đoạn ngắn. Nếu tìm được lõi, hãy mang nó lên mặt nước và trở về trạm phía tây đảo chính."],
}


func _show_journal() -> void:
	var charts := _diver.world_ref.expedition.charts
	_journal_button("", "Mục tiêu và điều khiển")
	for id: String in JOURNAL_DOCUMENTS:
		if charts.has(id):
			_journal_button(id, JOURNAL_DOCUMENTS[id][0])
	if charts.is_empty():
		_list.add_child(_wrapped("Tài liệu thu được khi khám phá sẽ xuất hiện ở đây."))
	if _selected_document.is_empty():
		_detail.add_child(DiveTheme.label("Mục tiêu hiện tại", 20))
		_detail.add_child(_wrapped(String(_diver.get_hud_state()["objective_text"])))
		_detail.add_child(DiveTheme.label("Điều khiển", 18))
		_detail.add_child(_wrapped("WASD di chuyển · Phím mũi tên chỉ xoay camera, không dùng để đi · Shift chạy/bơi nhanh · Space nổi lên · C/Ctrl lặn xuống."))
		_detail.add_child(_wrapped("[E] tương tác · [5] cầm máy cắt, giữ [E] hoặc chuột trái để cắt · [F] đèn · [Q] mồi cá · [H] sơ cứu."))
		_detail.add_child(_wrapped("[Tab] túi · [B] xây · [M] bản đồ · [G] phao · [K] kho bè · [N] ngủ · [F5] lưu."))
	else:
		var document: Array = JOURNAL_DOCUMENTS[_selected_document]
		_detail.add_child(DiveTheme.label(document[0], 20))
		_detail.add_child(_wrapped(document[1]))


func _journal_button(id: String, label: String) -> void:
	var button := _button(label, id == _selected_document)
	button.pressed.connect(func():
		_selected_document = id
		refresh()
	)
	_list.add_child(button)
