class_name ExpeditionMap
extends Control

signal close_requested

const SPAN := GameConfig.WORLD_EDGE * 2.0
const LEGEND := "Vùng sáng: đã khảo sát  ·  Cam: phao  ·  Hồng: túi đồ"
var diver: FirstPersonDiver
var _chart: Control
var _heading: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var veil := ColorRect.new()
	veil.color = Color("#081C29", 0.79)
	add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	veil.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card := PanelContainer.new()
	card.custom_minimum_size.x = 560.0
	card.add_theme_stylebox_override("panel", DiveTheme.panel(DiveTheme.INK, DiveTheme.SEA, 15))
	center.add_child(card)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	card.add_child(rows)
	var header := HBoxContainer.new()
	rows.add_child(header)
	_heading = DiveTheme.label("Bản đồ quần đảo", 22)
	_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_heading)
	var close := DiveTheme.button("Đóng [M / Esc]")
	close.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	close.pressed.connect(_close)
	header.add_child(close)
	_chart = Control.new()
	_chart.custom_minimum_size = Vector2(510.0, 510.0)
	_chart.draw.connect(_draw_chart)
	rows.add_child(_chart)
	rows.add_child(DiveTheme.label(LEGEND, 14, DiveTheme.MIST))
	hide()


func show_map() -> void:
	if diver == null:
		return
	var elapsed := diver.world_ref.expedition.clock / GameConfig.DAY_SECONDS
	_heading.text = "Bản đồ quần đảo · %02d:%02d" % [posmod(floori(elapsed * 24.0) + 6, 24), posmod(floori(elapsed * 1440.0), 60)]
	show()
	_chart.queue_redraw()


func _input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("toggle_map") or event.is_action_pressed("pause_game") or event.is_action_pressed("toggle_bag")):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	hide()
	close_requested.emit()


func _pixel(at: Vector2) -> Vector2:
	return (at + Vector2.ONE * GameConfig.WORLD_EDGE) / SPAN * _chart.size


func _draw_chart() -> void:
	if diver == null:
		return
	var world := diver.world_ref
	var exp := world.expedition
	var tile := _chart.size * (ExpeditionWorld.MAP_CELL / SPAN)
	var cells := ceili(GameConfig.WORLD_EDGE / ExpeditionWorld.MAP_CELL)
	var font: Font = load(DiveTheme.UI_FONT)
	_chart.draw_rect(Rect2(Vector2.ZERO, _chart.size), Color("#112737"))
	for i in range(-cells, cells):
		for j in range(-cells, cells):
			var cell := Vector2i(i, j)
			if not exp.explored.has(cell):
				continue
			var corner := Vector2(cell) * ExpeditionWorld.MAP_CELL
			var position := _pixel(corner)
			_chart.draw_rect(Rect2(position, tile + Vector2(0.3, 0.3)), Color("#28586B"))
			for u in 4:
				for v in 4:
					var sub := (Vector2(u, v) + Vector2(0.5, 0.5)) / 4.0
					var point := corner + sub * ExpeditionWorld.MAP_CELL
					var altitude := world.get_terrain_height(point.x, point.y)
					var tint := Color("#28586B").lerp(Color("#142F4B"), clampf(-altitude / 60.0, 0.0, 1.0))
					if altitude >= 0.0:
						tint = Color("#E2C997").lerp(Color("#5B8D60"), clampf(altitude / 4.0, 0.0, 1.0))
					_chart.draw_rect(Rect2(position + Vector2(u, v) * tile * 0.25, tile * 0.25 + Vector2(0.3, 0.3)), tint)
			_chart.draw_rect(Rect2(position, tile), Color(0.77, 0.92, 0.87, 0.14), false, 1.0)
	for id: String in ExpeditionWorld.SITES:
		var at: Vector2 = ExpeditionWorld.SITES[id]
		var visited := exp.explored.has(ExpeditionWorld.cell_at(at))
		var sighted := id in ["survey", "observatory"] and exp.charts.has(ExpeditionWorld.COASTAL_CHART)
		if not visited and not sighted:
			continue
		var pixel := _pixel(at)
		var color := DiveTheme.SHELL if visited else DiveTheme.MIST
		var text := String(ExpeditionWorld.SITE_NAMES[id]) if visited else "≈ " + String(ExpeditionWorld.SITE_NAMES[id])
		_chart.draw_circle(pixel, 3.5, color)
		_chart.draw_string(font, pixel + Vector2(7, 5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, color)
	for i in exp.buoys.size():
		var at := exp.buoys[i]
		var pixel := _pixel(Vector2(at.x, at.z))
		_chart.draw_circle(pixel, 4.5, Color("#F8B873"))
		_chart.draw_string(font, pixel + Vector2(5, -5), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#F8B873"))
	for cache in exp.caches:
		if not (cache.get_meta("storage") as InventoryContainer).is_empty_all():
			var pixel := _pixel(Vector2(cache.position.x, cache.position.z))
			if cache.get_meta("priority", false):
				_chart.draw_circle(pixel, 6.0, Color("#F3E078"))
				_chart.draw_string(font, pixel + Vector2(9.0, -6.0), "Lõi tín hiệu", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#F3E078"))
			else:
				_chart.draw_circle(pixel, 4.5, Color("#EFA0A9"))
	if exp.raft_unlocked:
		var boat_at := world._dock_raft.position
		_chart.draw_circle(_pixel(Vector2(boat_at.x, boat_at.z)), 3.8, Color("#E6DC95"))
	var center := _pixel(Vector2(diver.position.x, diver.position.z))
	var head := Vector2(-diver.global_basis.z.x, -diver.global_basis.z.z).normalized()
	var side := head.orthogonal()
	_chart.draw_colored_polygon(PackedVector2Array([center + head * 10.0, center - head * 5.0 + side * 5.0, center - head * 5.0 - side * 5.0]), Color("#8AF1DE"))
	_chart.draw_string(font, Vector2(12.0, 23.0), "↑ Bắc", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, DiveTheme.MIST)
	_chart.draw_string(font, Vector2(12.0, _chart.size.y - 12.0), "0       100 m", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, DiveTheme.MIST)
	_chart.draw_line(Vector2(13.0, _chart.size.y - 7.0), Vector2(13.0 + _chart.size.x * 100.0 / SPAN, _chart.size.y - 7.0), DiveTheme.MIST, 2.0)
