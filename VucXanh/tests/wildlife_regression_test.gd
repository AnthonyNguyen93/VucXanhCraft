extends "res://tests/wilderness_test.gd"


func _run() -> void:
	SaveManager.configure_test_run("wildlife_regression")
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as MainScene
	root.add_child(main)
	main.start_new_game()
	main.hud.dismiss_quest_board()
	var d := main.diver
	var w := main.world
	var exp := w.expedition
	d.autosave_enabled = false
	d.set_physics_process(false)
	await physics_frame
	var shark := exp.wildlife["shark_channel_0"] as WildlifeAnimal
	shark.position += Vector3(1, 0, 0)
	var at := shark.position
	_check(SaveManager.save_state(d.serialize_all()), "Write full-health wildlife to disk")
	shark.reset()
	d.deserialize_all(SaveManager.load_state())
	_check(shark.position.is_equal_approx(at), "Reload preserves patrolling shark position at full HP")

	shark.position = shark.home + Vector3.RIGHT * 24
	shark.strike(8, Vector3.ZERO)
	shark.collect(d.bag)
	d.global_position = shark.home
	shark.tick(331, d, w)
	_check(shark.harvested and shark.collision_layer == 0, "Expired timer waits while diver is at spawn")
	d.global_position += Vector3.LEFT * 24
	shark.tick(0.1, d, w)
	_check(not shark.harvested and shark.position == shark.home, "Return to spawn after diver leaves")

	for animal: WildlifeAnimal in exp.wildlife.values():
		if animal.species in ["shark", "squid", "octopus"]:
			var floor_y := w.get_terrain_height(animal.home.x, animal.home.z)
			var clearance := 0.38 if animal.species == "octopus" else 0.85
			_check(animal.home.y >= floor_y + clearance - 0.001, animal.uid + " spawn respects swim clearance")
			var before := animal.position
			animal._travel(before + Vector3.RIGHT, 1.0, 0.05, w)
			_check(animal.position.distance_to(before) > 0.01, animal.uid + " can leave home")
			animal.reset()

	var boar := exp.wildlife["boar_home_0"] as WildlifeAnimal
	for animal: WildlifeAnimal in [boar, shark]:
		await _check_cover(d, w, animal)
	d.is_submerged = false
	d.unlocked_gear["stone_axe"] = true
	d.select_harvest_tool(6)
	_aim(d, boar.home + Vector3(0, 0, 3.4), boar.home + Vector3.UP * 0.5)
	await physics_frame
	d._try_hunt_targeted()
	_check(d.current_target == boar and "Lại gần" in d.current_prompt and boar.health == 4, "Axe prompt and strike both reject distant boar")
	d.unlocked_gear["fish_spear"] = true
	d.select_harvest_tool(8)
	d._update_look_ray()
	_check("[Click]" in d.current_prompt and d._try_hunt_targeted() and boar.health == 2, "Spear reaches the same boar")
	d._catch_cooldown = 0
	d.select_harvest_tool(6)
	var palm := exp.deposits["home_palm_0"] as HarvestNode
	_aim(d, palm.position + Vector3(0, 0, 4.0), palm.position + Vector3.UP * 0.38)
	await physics_frame
	_check(not d.try_harvest() and d.current_target == palm and "Lại gần" in d.current_prompt, "Harvest ray rejects palm outside three metres")
	var fish := w.fish[0]
	fish.catch_fish()
	fish.step(36, 0, fish.home, true, -4.0)
	_check(not fish.visible, "Fish delay respawn when the diver is beside their home")
	fish.step(0.1, 0, fish.home + 5 * Vector3.RIGHT, true, -4.0)
	_check(fish.visible, "Fish respawn after the diver leaves")
	var saved := exp.save_state()
	for id in ["shark_south_0", "squid_south_1", "octopus_north_1"]:
		_check(exp.wildlife.has(id), id + " has a viable habitat")
	saved["wildlife"]["shark_channel_0"] = {"health": 6, "at": [-15.0, -1.0, 1.0]}
	exp.load_state(saved, false)
	_check(shark.health == 6 and shark.position == shark.home, "Repair a stranded live shark from an older v2 record")
	var icons := {}
	for kind in ["boar", "venison", "squid", "octopus", "shark"]:
		for prefix in ["raw_", "roasted_"]:
			var id: String = GameConfig.ITEMS[prefix + kind]["icon"]
			if DiveTheme.icon(id) != null:
				icons[id] = true
	_check(icons.size() == 10, "Raw and cooked wildlife foods have ten distinct textures")
	d.bag.add_item("roasted_boar", 1)
	d.bag.add_item("roasted_shark", 1)
	main.hud.apply_state(d.get_hud_state())
	var first := main.hud._food_icon.texture
	d.survival.hunger = 10
	d.consume_quick_food()
	main.hud.apply_state(d.get_hud_state())
	_check(first == DiveTheme.icon("icon_roasted_shark") and main.hud._food_icon.texture == DiveTheme.icon("icon_roasted_boar"), "Hotbar follows quick meal priority")
	main.hud.show_victory_screen()
	root.push_input(_key(KEY_ESCAPE), true)
	_check(not d.is_modal_open and not main.hud._victory_backdrop.visible, "Esc dismisses the victory screen before simulation resumes")
	d.is_submerged = false
	d.unlocked_gear["stone_axe"] = true
	d.select_harvest_tool(6)
	_aim(d, boar.home + Vector3(0, 0, 1.8), boar.home + Vector3.UP * 0.5)
	await physics_frame
	d._update_look_ray()
	_check(d.current_target == boar and "[Click]" in d.current_prompt, "Axe prompt appears at close range")
	d.select_empty_hand()
	d._update_look_ray()
	_check(d.current_target == boar and "[Click]" not in d.current_prompt, "No hunt action with empty hands")
	main.hud.show_title_screen(true)
	_check(root.disable_3d, "Opaque title screen suspends 3D rendering")
	main.hud.show_toast("Không thể đọc file lưu")
	_check(main.hud._title_error.is_visible_in_tree() and "file lưu" in main.hud._title_error.text, "Load failure stays visible over menu art")
	main.hud.hide_title_screen()
	_check(not root.disable_3d, "Leaving menu restores 3D rendering")
	SaveManager.cleanup_test_run("wildlife_regression")
	print("WILDLIFE_REGRESSION_SUMMARY: passed=%d failed=%d" % [_passes, _failures])
	quit(0 if _failures == 0 else 1)


func _check_cover(d: FirstPersonDiver, w: IslandReefWorld, animal: WildlifeAnimal) -> void:
	d.is_submerged = not animal.on_land()
	d.global_position = animal.home + Vector3(0, 0, 0.9)
	if d.is_submerged:
		d.global_position -= d.head_pivot.position
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3, 4, 0.1)
	shape.shape = box
	wall.add_child(shape)
	wall.position = animal.home + Vector3(0, 0, 0.45)
	w.add_child(wall)
	await physics_frame
	var hp := d.survival.health
	animal._state = WildlifeAnimal.Behavior.CHARGE
	animal._state_time = 1
	animal.tick(0.016, d, w)
	_check(d.survival.health == hp, animal.species + " cannot hit through cover during charge")
	wall.queue_free()
	await physics_frame
	animal._state = WildlifeAnimal.Behavior.CHARGE
	animal._state_time = 1
	animal.tick(0.016, d, w)
	_check(d.survival.health == hp - float(animal.spec["damage"]), animal.species + " can hit after removing cover")
	animal.reset()
