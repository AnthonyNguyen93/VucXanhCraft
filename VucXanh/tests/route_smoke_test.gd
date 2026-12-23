extends SceneTree

var _failures: Array[String] = []
var _total: int = 0
var _passed: int = 0
var _skipped: int = 0


func _init() -> void:
	SaveManager.configure_test_run("route_smoke")
	SaveManager.delete_save()
	call_deferred("_run")


func _check(cond: bool, msg: String) -> void:
	_total += 1
	if cond:
		_passed += 1
		print("[PASS] ", msg)
	else:
		_failures.append(msg)
		printerr("[FAIL] ", msg)


func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	var main := packed.instantiate() as MainScene
	root.add_child(main)
	await _step_physics(6)

	var d := main.diver
	var h := main.hud
	var w := main.world

	_check("3 gỗ trôi" in h._objective_label.text and "Suối Tây Bắc" in h._objective_label.text,
		"Fresh spawn shows the first build cost and where to drink")
	d.survival.tank_air_seconds = 10.0
	h.apply_state(d.get_hud_state())
	_check(h._o2_bar.value == 10.0 and not h._depth_row.visible and "hồi hơi" in h._alert_label.text,
		"At the surface a nearly empty tank is visible even with full lungs")
	d.survival.refill_air_tank()

	var camp_pos := Vector3(-20.0, 1.5, 12.0)
	for piece_id in ["foundation", "chest", "campfire"]:
		w.spawn_placed_piece(piece_id, camp_pos, 0.0)
		camp_pos.x -= 3.0
	h.apply_state(d.get_hud_state())
	_check("Xuồng cứu hộ · Đông" in h._objective_label.text and "đồng và cao su" in h._objective_label.text,
		"After building the camp the HUD shows the boat bearing and salvage to collect")
	w.clear_placed_pieces()
	await _step_physics(1)

	# Layout in the reference viewport, including the visible content of the sprite.
	var vp := h.get_viewport_rect().size
	var grip := h._vm_sprite.get_global_transform() * (h._vm_sprite.size * Vector2(0.5, 0.65))
	var tool_tip := h._vm_sprite.get_global_transform() * (h._vm_sprite.size * Vector2(0.46, 0.4))
	_check(grip.x > vp.x * 0.75, "Tool grip sits on the right")
	_check(tool_tip.y > vp.y * 0.58, "Tool tip stays below the aiming point")
	_check(grip.x > h._hotbar_root.get_global_rect().end.x + 32.0, "Hand stays clear of the hotbar")

	# 2. Hand/torch pose switching & dive light toggle
	d.select_empty_hand()
	await process_frame
	_check(d.equipped_slot == 0 and not d.torch_lit and not d.dive_light.visible, "Empty hand slot clears torch light")
	d.equip_torch(true)
	await process_frame
	_check(d.equipped_slot == 1 and d.torch_lit and d.dive_light.visible, "Torch equipped and illuminated")
	d.toggle_torch()
	await process_frame
	_check(d.equipped_slot == 1 and not d.torch_lit and not d.dive_light.visible, "Torch toggles off while staying equipped")

	# 3. Walk onto pier -> enter water -> dive -> reach wreck entrance
	d.global_position = Vector3(-4.5, w.get_terrain_height(-4.5, 0.0) + 0.15, 0.0)
	d.rotation.y = deg_to_rad(-90.0)
	await _step_physics(6)
	var start_x := d.global_position.x
	Input.action_press("move_forward")
	await _step_physics(90)
	Input.action_release("move_forward")
	_check(d.global_position.x > start_x + 4.0, "Walked smoothly onto wooden pier (x=%.1f -> %.1f)" % [start_x, d.global_position.x])

	# Move to sea steps and submerge cleanly into lagoon
	d.global_position = Vector3(18.0, -2.5, 0.5)
	d.pitch = deg_to_rad(-24.0)
	d.head_pivot.rotation.x = d.pitch
	await _step_physics(25)
	_check(d.is_submerged and d.survival.depth_meters > 0.2 and h._o2_section.visible, "Water immersion activates O2 & depth HUD prominence (depth=%.2fm)" % d.survival.depth_meters)
	var o2_before := d.survival.get_total_o2_seconds()
	await _step_physics(60)
	_check(d.survival.get_total_o2_seconds() < o2_before, "Oxygen drains while submerged underwater")

	# Swim into WreckBeacon entrance trigger
	var reached := [false]
	w.wreck_entrance_reached.connect(func(): reached[0] = true)
	d.global_position = w._wreck_beacon.global_position
	await _step_physics(6)
	_check(reached[0], "Reaching sunken ship doorway triggers WreckBeacon")

	main.queue_free()
	await process_frame
	SaveManager.cleanup_test_run("route_smoke")
	print("ROUTE_SMOKE_SUMMARY: total=%d passed=%d failed=%d skipped=%d" % [_total, _passed, _failures.size(), _skipped])
	if _failures.is_empty():
		print("ALL_ROUTE_SMOKE_TESTS_PASSED (%d/%d)" % [_passed, _total])
		quit(0)
	else:
		printerr("FAILURES: ", _failures)
		quit(1)


func _step_physics(n: int) -> void:
	for _i in n:
		await physics_frame
		await process_frame
