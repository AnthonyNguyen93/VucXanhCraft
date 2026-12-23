extends SceneTree

var _failures := 0
var _total := 0


func _init() -> void:
	SaveManager.configure_test_run("playtest_regression")
	call_deferred("_run")


func _check(ok: bool, label: String) -> void:
	_total += 1
	if not ok:
		_failures += 1
		printerr("[FAIL] ", label)
	else:
		print("[PASS] ", label)


func _run() -> void:
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as MainScene
	root.add_child(main)
	await _step(3)
	var d := main.diver
	var w := main.world
	var h := main.hud
	d.autosave_enabled = false

	d.global_position = Vector3(-8.2, w.get_terrain_height(-8.2, 0.85) + 0.10, 0.85)
	d.rotation.y = 0.0
	await _step(4)
	Input.action_press("move_forward")
	await _step(40)
	Input.action_release("move_forward")
	_check(d.global_position.y >= 1.00 and d.global_position.z < -1.4,
		"Walking without jump fully crosses the shelter ramp onto the deck (y=%.2f, z=%.2f)" %
		[d.global_position.y, d.global_position.z])
	d.global_transform = w.get_spawn_transform()
	d.velocity = Vector3.ZERO
	await _step(2)

	d.set_build_mode(true)
	h._build_buttons[3].pressed.emit()
	d.rotate_build_preview()
	_check(d.selected_build_id == "doorway" and d._ghost.get_child_count() >= 3
		and d._ghost.get_children().all(func(node): return node is MeshInstance3D)
		and is_equal_approx(d._ghost.rotation_degrees.y, 90.0),
		"Clicking the doorway creates an open, rotated preview with no collision")
	h.show_toast("Hết nước uống! Tìm Suối nước ngọt phía Tây Bắc đảo.")
	await _step(2)
	_check(h._toast_panel.size.y < 80.0
		and not h._toast_panel.get_global_rect().intersects(h._build_panel.get_global_rect()),
		"Toast fits its text below the build controls without covering the scene")
	d.cancel_build_mode()

	d.global_position = Vector3(16.0, -2.7, 5.0)
	d.rotation.y = -PI * 0.5
	d.pitch = 0.0
	d.head_pivot.rotation.x = 0.0
	await _step(2)
	root.push_input(_key(KEY_TAB), true)
	var air := d.survival.get_total_o2_seconds()
	var time := d.survival.simulation_time_seconds
	var fish_pos := w.fish[0].position
	await _step(14)
	_check(h.craft_panel.visible and air == d.survival.get_total_o2_seconds()
		and time == d.survival.simulation_time_seconds and fish_pos == w.fish[0].position,
		"Tab opens while submerged and suspends oxygen, time and wildlife")
	root.push_input(_key(KEY_TAB), true)
	await _step(2)
	_check(not h.craft_panel.visible and not d.is_modal_open and h._o2_label.text.begins_with("O2"),
		"Second Tab closes immediately and the dive HUD uses O2")

	var audio_cues: Array[String] = []
	d.sound_cue.connect(func(cue: String): audio_cues.append(cue))
	root.push_input(_key(KEY_2), true)
	var equipped_lit := d.torch_lit
	root.push_input(_left_click(), true)
	var click_extinguished := not d.torch_lit
	root.push_input(_key(KEY_F), true)
	_check(equipped_lit and click_extinguished and d.torch_lit and d.dive_light.visible
		and audio_cues.count("torch") == 3, "Both left click and F toggle the equipped torch and trigger audio")
	root.push_input(_key(KEY_1), true)

	var swimmer := w.fish[0]
	d.set_paused(true)
	swimmer.position = d.head_pivot.global_position + Vector3.RIGHT * 1.2
	await _step(3)
	d.set_paused(false)
	_check(not d.try_interact_targeted(), "E does not harvest swimming fish")
	root.push_input(_left_click(), true)
	_check(d.bag.count_item("raw_fish") == 1 and not swimmer.visible,
		"Aimed bare-hand left click grants raw fish and removes the swimmer")
	_check(not d.try_catch_fish(), "The catch cooldown prevents repeated harvest")

	var vent := w._vent_source
	d.global_position = vent - Vector3.UP * 0.30
	d.survival.tank_air_seconds = 40.0
	await _step(3)
	_check(d.survival.tank_air_seconds > 62.0 and d.survival.tank_air_seconds < 65.0
		and w._vent_refill_cooldown > 0.0, "Vent refills a partial shot of air and starts its cooldown")
	var jelly: Node3D = w._jellies[0]["node"]
	d.global_position = jelly.global_position - Vector3.UP * 0.8
	d.survival.health = 100.0
	await _step(3)
	_check(d.survival.health == 88.0 and d._sting_push.length() > 0.1,
		"Jelly proximity deals one sting and gives a knockback impulse")

	var box: PickupItem
	for item in w.world_items:
		if item.uid == "shelter_supplies":
			box = item
			break
	d.global_position = box.position + Vector3(0.0, -0.27, 1.38)
	await _step(2)
	_aim(d, box.global_position)
	_check(d.try_interact_targeted() and d.bag.count_item("clean_water") == 1,
		"The shelter chest can be interacted with through the normal ray")
	_check(d.try_interact_targeted() and d.bag.count_item("clean_water") == 1,
		"The opened shelter chest answers without duplicating its supply")
	d.set_paused(true)
	h.save_requested.emit()
	var saved := SaveManager.load_state()
	_check(not saved.is_empty() and "shelter_supplies" in saved["collected_uids"]
		and h._toast_label.text == "Đã lưu tiến trình." and h._toast_panel.visible,
		"Pause save writes the one-time supply state and shows confirmation")

	main.queue_free()
	await process_frame
	SaveManager.cleanup_test_run("playtest_regression")
	print("PLAYTEST_REGRESSION_SUMMARY: total=%d passed=%d failed=%d" % [_total, _total - _failures, _failures])
	quit(0 if _failures == 0 else 1)


func _step(n: int) -> void:
	for i in n:
		await physics_frame
		await process_frame


func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	return event


func _left_click() -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = root.get_visible_rect().get_center()
	event.pressed = true
	return event


func _aim(diver: FirstPersonDiver, at: Vector3) -> void:
	var aim := at - diver.head_pivot.global_position
	diver.rotation.y = atan2(-aim.x, -aim.z)
	diver.pitch = atan2(aim.y, Vector2(aim.x, aim.z).length())
	diver.head_pivot.rotation.x = diver.pitch
