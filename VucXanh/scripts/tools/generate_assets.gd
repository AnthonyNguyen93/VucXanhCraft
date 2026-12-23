extends SceneTree

## Asset generator built from scratch for the fresh VỰC XANH visual slice:
## 1. Centered bottom-entry 2D hand & torch poses (empty hand, torch off, torch lit)
## 2. Clean gouache HUD & hotbar icons (empty hand, dive torch, O2 tank, depth, heart)
## 3. Subtle painterly textures (grain, planks, wreck hull planks, wave sail emblem)
## 4. Saved ShaderMaterial (.tres) palette and smoothed ArrayMesh (.tres) models

const GM := preload("res://scripts/world/gouache_meshes.gd")
const TEX_DIR := "res://assets/textures"
const SPRITES_DIR := "res://assets/sprites"
const MAT_DIR := "res://assets/materials"
const MOD_DIR := "res://assets/models"
const AUDIT_SHEET := "res://scratch/_centered_hand_audit.png"


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	for d in [TEX_DIR, SPRITES_DIR, MAT_DIR, MOD_DIR]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))

	_generate_textures()
	await _generate_centered_hand_sprites()
	await _generate_hud_icons()
	_save_materials_and_models()

	print("FRESH_VUC_XANH_ASSETS_OK")
	quit(0)


func _generate_textures() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261126

	var grain := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var v := 0.5 + (rng.randf() - 0.5) * 0.20 + sin(float(x) * 0.20) * 0.04 + cos(float(y) * 0.16) * 0.04
			grain.set_pixel(x, y, Color(v, v, v, 1.0))
	grain.save_png(ProjectSettings.globalize_path(TEX_DIR + "/painterly_grain.png"))

	_make_plank_tex(ProjectSettings.globalize_path(TEX_DIR + "/wood_planks.png"), Color("#B67E4E"), Color("#99653B"), Color("#7B4E2B"), rng)
	_make_plank_tex(ProjectSettings.globalize_path(TEX_DIR + "/wreck_wood.png"), Color("#64574A"), Color("#52483E"), Color("#3C3833"), rng)

	var sail := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	sail.fill(Color("#F6EFE2"))
	for y in 256:
		for x in 256:
			var dx := float(x - 128) / 56.0
			var dy := float(y - 124) / 56.0
			if dx * dx + dy * dy < 0.72 and sin(dx * 3.1 + dy * 1.4) > 0.15 and absf(dy) < 0.52:
				sail.set_pixel(x, y, Color("#3B9896"))
	sail.save_png(ProjectSettings.globalize_path(TEX_DIR + "/sail_emblem.png"))


func _make_plank_tex(path: String, c_a: Color, c_b: Color, seam: Color, rng: RandomNumberGenerator) -> void:
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	var rows := 5
	var rh := 256 / rows
	for y in 256:
		var row_i := y / rh
		var local_y := y % rh
		var base := c_a if row_i % 2 == 0 else c_b
		for x in 256:
			var col := base
			if local_y < 3 or local_y >= rh - 2:
				col = seam
			else:
				var streak := sin(float(x) * 0.09 + float(row_i) * 2.1) * 0.03 + (rng.randf() - 0.5) * 0.02
				col = Color(clampf(base.r + streak, 0.0, 1.0), clampf(base.g + streak, 0.0, 1.0), clampf(base.b + streak, 0.0, 1.0), 1.0)
			img.set_pixel(x, y, col)
	img.save_png(path)


func _generate_centered_hand_sprites() -> void:
	var poses := ["hand_center_empty", "hand_center_torch_off", "hand_center_torch_on", "hand_center_cutter", "hand_center_build"]
	var captured: Array[Image] = []
	for pose_id in poses:
		var vp := SubViewport.new()
		vp.size = Vector2i(512, 512)
		vp.transparent_bg = true
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		vp.msaa_2d = Viewport.MSAA_4X
		root.add_child(vp)

		var drawer := _CenteredHandDrawer.new()
		drawer.pose_id = pose_id
		drawer.size = Vector2(512, 512)
		vp.add_child(drawer)

		await process_frame
		await process_frame
		var img := vp.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		img.save_png(ProjectSettings.globalize_path("%s/%s.png" % [SPRITES_DIR, pose_id]))
		captured.append(img)
		vp.queue_free()

	var audit := Image.create(512 * poses.size(), 512, false, Image.FORMAT_RGBA8)
	audit.fill(Color("#155365"))
	for i in captured.size():
		audit.blend_rect(captured[i], Rect2i(0, 0, 512, 512), Vector2i(i * 512, 0))
	var audit_path := ProjectSettings.globalize_path(AUDIT_SHEET)
	DirAccess.make_dir_recursive_absolute(audit_path.get_base_dir())
	audit.save_png(audit_path)


func _generate_hud_icons() -> void:
	var icons := [
		"icon_hand", "icon_torch", "icon_o2", "icon_depth", "icon_heart",
		"icon_wood", "icon_stone", "icon_fiber", "icon_coconut", "icon_raw_fish",
		"icon_cooked_fish", "icon_water", "icon_copper", "icon_rubber", "icon_quartz",
		"icon_coral", "icon_module", "icon_core", "icon_cutter", "icon_fins",
		"icon_bag", "icon_build", "icon_hunger", "icon_thirst"
	]
	for icon_id in icons:
		var vp := SubViewport.new()
		vp.size = Vector2i(128, 128)
		vp.transparent_bg = true
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		vp.msaa_2d = Viewport.MSAA_4X
		root.add_child(vp)

		var drawer := _HudIconDrawer.new()
		drawer.icon_id = icon_id
		drawer.size = Vector2(128, 128)
		vp.add_child(drawer)

		await process_frame
		await process_frame
		var img := vp.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		img.save_png(ProjectSettings.globalize_path("%s/%s.png" % [SPRITES_DIR, icon_id]))
		vp.queue_free()


func _save_materials_and_models() -> void:
	var surface_shader := load("res://assets/shaders/gouache_surface.gdshader")
	var grain_tex := load("res://assets/textures/painterly_grain.png")

	var palette := {
		"mat_wood_planks": [Color.WHITE, Color("#734C32"), "res://assets/textures/wood_planks.png", Vector2(2.2, 2.2), Color.BLACK, 0.0],
		"mat_wood_warm": [Color("#B57A48"), Color("#784C2E"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_wood_dark": [Color("#7D5031"), Color("#4B301E"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_canvas_cream": [Color("#F6ECD7"), Color("#CDBDA1"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_sail_emblem": [Color.WHITE, Color("#C6BBA7"), "res://assets/textures/sail_emblem.png", Vector2(1.0, 1.0), Color.BLACK, 0.0],
		"mat_palm_trunk": [Color("#986B49"), Color("#5E412D"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_foliage_green": [Color("#549456"), Color("#326646"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_foliage_bright": [Color("#6CAE5D"), Color("#3E784B"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_hibiscus_coral": [Color("#EA6B56"), Color("#993E3B"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_coastal_stone": [Color("#77878D"), Color("#4C6069"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_barrel_teal": [Color("#2D828C"), Color("#19505C"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_lantern_warm": [Color("#FFD888"), Color("#E69C55"), "", Vector2.ONE, Color("#FFC96E"), 1.35],
		"mat_island_far_a": [Color("#5CA580"), Color("#3D7A66"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_island_far_b": [Color("#438876"), Color("#2E615E"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_cloud_soft": [Color("#FAF1E8"), Color("#DEC6BE"), "", Vector2.ONE, Color("#FAF1E8"), 0.14],
		"mat_uw_rock_near": [Color("#275E6E"), Color("#133D4E"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_uw_rock_mid": [Color("#2E7385"), Color("#194C5F"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_uw_rock_far": [Color("#18485A"), Color("#0F3142"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_coral_orange": [Color("#EE7450"), Color("#9B4338"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_coral_warm": [Color("#E48C68"), Color("#944C42"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_kelp_green": [Color("#4E8E5A"), Color("#21584A"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_fish_silver": [Color("#D2ECE5"), Color("#6EAAB0"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_jelly_glow": [Color("#79E7F2"), Color("#41A4BC"), "", Vector2.ONE, Color("#6AE2F2"), 0.95],
		"mat_wreck_wood": [Color.WHITE, Color("#243943"), "res://assets/textures/wreck_wood.png", Vector2(2.6, 2.0), Color.BLACK, 0.0],
		"mat_wreck_trim": [Color("#485B60"), Color("#1D333E"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_wreck_bay_dark": [Color("#11252F"), Color("#0B1A22"), "", Vector2.ONE, Color.BLACK, 0.0],
		"mat_wreck_bay_frame": [Color("#7D6348"), Color("#3E3936"), "", Vector2.ONE, Color("#C9854B"), 0.14],
	}
	for mname in palette.keys():
		var d: Array = palette[mname]
		var mat := ShaderMaterial.new()
		mat.shader = surface_shader
		mat.set_shader_parameter("lit_color", d[0])
		mat.set_shader_parameter("shadow_color", d[1])
		mat.set_shader_parameter("grain_tex", grain_tex)
		if String(d[2]) != "":
			mat.set_shader_parameter("use_albedo_tex", true)
			mat.set_shader_parameter("albedo_tex", load(String(d[2])))
			mat.set_shader_parameter("uv_scale", d[3])
		else:
			mat.set_shader_parameter("use_albedo_tex", false)
		mat.set_shader_parameter("emission_color", d[4])
		mat.set_shader_parameter("emission_strength", float(d[5]))
		ResourceSaver.save(mat, "%s/%s.tres" % [MAT_DIR, mname])

	var terrain_mat := ShaderMaterial.new()
	terrain_mat.shader = load("res://assets/shaders/gouache_terrain.gdshader")
	terrain_mat.set_shader_parameter("grain_tex", grain_tex)
	ResourceSaver.save(terrain_mat, MAT_DIR + "/mat_terrain.tres")

	var water_mat := ShaderMaterial.new()
	water_mat.shader = load("res://assets/shaders/gouache_water.gdshader")
	ResourceSaver.save(water_mat, MAT_DIR + "/mat_water.tres")

	var beam_mat := ShaderMaterial.new()
	beam_mat.shader = load("res://assets/shaders/underwater_beam.gdshader")
	ResourceSaver.save(beam_mat, MAT_DIR + "/mat_sun_beam.tres")

	var shadow_grad := Gradient.new()
	shadow_grad.colors = PackedColorArray([Color(0.24, 0.18, 0.12, 0.25), Color(0.24, 0.18, 0.12, 0.11), Color(0.24, 0.18, 0.12, 0.0)])
	shadow_grad.offsets = PackedFloat32Array([0.0, 0.52, 1.0])
	var shadow_tex := GradientTexture2D.new()
	shadow_tex.gradient = shadow_grad
	shadow_tex.fill = GradientTexture2D.FILL_RADIAL
	shadow_tex.fill_from = Vector2(0.5, 0.5)
	shadow_tex.fill_to = Vector2(0.96, 0.5)
	shadow_tex.width = 64
	shadow_tex.height = 64
	var contact_mat := StandardMaterial3D.new()
	contact_mat.albedo_texture = shadow_tex
	contact_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	contact_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	contact_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	contact_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	ResourceSaver.save(contact_mat, MAT_DIR + "/mat_contact_shadow.tres")

	# Models
	ResourceSaver.save(GM.build_coastal_boulder(1), MOD_DIR + "/boulder_a.tres")
	ResourceSaver.save(GM.build_coastal_boulder(2), MOD_DIR + "/boulder_b.tres")
	ResourceSaver.save(GM.build_island_silhouette(1), MOD_DIR + "/island_a.tres")
	ResourceSaver.save(GM.build_island_silhouette(2), MOD_DIR + "/island_b.tres")
	ResourceSaver.save(GM.build_soft_cloud(), MOD_DIR + "/cloud_soft.tres")
	ResourceSaver.save(GM.build_palm_frond(), MOD_DIR + "/palm_frond.tres")
	ResourceSaver.save(GM.build_leaf_cluster(), MOD_DIR + "/leaf_cluster.tres")
	ResourceSaver.save(GM.build_hibiscus(), MOD_DIR + "/hibiscus.tres")
	ResourceSaver.save(GM.build_draped_awning(6.2, 4.4), MOD_DIR + "/draped_awning.tres")
	ResourceSaver.save(GM.build_curved_chest_lid(), MOD_DIR + "/chest_lid.tres")
	ResourceSaver.save(GM.build_rock_arch(), MOD_DIR + "/rock_arch.tres")
	ResourceSaver.save(GM.build_coral_fan(), MOD_DIR + "/coral_fan.tres")
	ResourceSaver.save(GM.build_coral_cluster(), MOD_DIR + "/coral_cluster.tres")
	ResourceSaver.save(GM.build_kelp_ribbon(), MOD_DIR + "/kelp_ribbon.tres")
	ResourceSaver.save(GM.build_fish(), MOD_DIR + "/fish.tres")
	ResourceSaver.save(GM.build_raft_hull(), MOD_DIR + "/raft_hull.tres")
	ResourceSaver.save(GM.build_wreck_hull(), MOD_DIR + "/wreck_hull.tres")


class _CenteredHandDrawer extends Control:
	var pose_id: String = "hand_center_empty"

	func _draw() -> void:
		var skin := Color("#E8AE85")
		var skin_sh := Color("#CC8C66")
		var glove := Color("#294658")
		var glove_hi := Color("#3E6278")
		var glove_sh := Color("#1B313F")
		var wrist_dark := Color("#1E3544")

		# Natural slightly angled right forearm entering from bottom-center (x ≈ 296, y = 524) toward centered wrist/grip (x = 256)
		_tapered_limb(Vector2(296, 524), Vector2(260, 408), 40.0, 29.0, skin)
		_tapered_limb(Vector2(314, 524), Vector2(276, 410), 15.0, 12.0, skin_sh)

		# Sleek dark diving cuff around centered wrist
		_tapered_limb(Vector2(266, 434), Vector2(256, 386), 31.0, 28.0, wrist_dark)
		draw_line(Vector2(229, 406), Vector2(283, 404), glove_hi, 7.0, true)

		if pose_id == "hand_center_empty":
			# Relaxed foreshortened palm arched softly forward, centered around x = 256 well below crosshair
			draw_polygon(PackedVector2Array([
				Vector2(220, 396), Vector2(215, 344), Vector2(236, 322),
				Vector2(276, 322), Vector2(293, 348), Vector2(284, 396)
			]), [glove])
			draw_circle(Vector2(254, 358), 34.0, glove)
			draw_circle(Vector2(246, 348), 24.0, glove_hi)

			# Relaxed thumb curving forward-inward
			draw_line(Vector2(224, 370), Vector2(202, 342), glove, 20.0, true)
			draw_line(Vector2(202, 342), Vector2(196, 320), skin_sh, 15.0, true)
			draw_line(Vector2(202, 340), Vector2(198, 318), skin, 13.0, true)
			draw_circle(Vector2(198, 318), 6.8, skin)

			# Four gently arched foreshortened fingers (relaxed first-person hand, NOT rigid open palm)
			var fingers := [
				[Vector2(226, 328), Vector2(223, 304), Vector2(224, 290), 14.0],
				[Vector2(245, 324), Vector2(244, 298), Vector2(246, 282), 14.5],
				[Vector2(264, 326), Vector2(266, 302), Vector2(268, 288), 14.0],
				[Vector2(281, 334), Vector2(286, 314), Vector2(288, 302), 12.5],
			]
			for f in fingers:
				draw_line(f[0], f[1], glove_hi, float(f[3]), true)
				draw_line(f[1], f[2], skin, float(f[3]) * 0.88, true)
				draw_circle(f[2], float(f[3]) * 0.44, skin)
		elif pose_id == "hand_center_cutter":
			var cutter_body := Color("#D9744E")
			var cutter_hi := Color("#EE936E")
			var cutter_dark := Color("#8B432C")
			var nozzle := Color("#74E8DF")
			draw_line(Vector2(262, 404), Vector2(248, 286), cutter_dark, 54.0, true)
			draw_line(Vector2(262, 404), Vector2(248, 286), cutter_body, 48.0, true)
			draw_line(Vector2(252, 404), Vector2(238, 286), cutter_hi, 14.0, true)
			draw_polygon(PackedVector2Array([
				Vector2(232, 288), Vector2(264, 288), Vector2(250, 210), Vector2(244, 210)
			]), [nozzle])
			draw_circle(Vector2(247, 208), 8.0, Color("#FFFFFF"))
			draw_polygon(PackedVector2Array([
				Vector2(222, 394), Vector2(220, 344), Vector2(290, 344), Vector2(294, 394)
			]), [glove_sh])
			draw_circle(Vector2(256, 372), 31.0, glove)
			draw_line(Vector2(226, 366), Vector2(228, 326), glove_hi, 19.0, true)
			draw_line(Vector2(228, 326), Vector2(241, 304), skin, 14.0, true)
			draw_circle(Vector2(241, 304), 7.0, skin)
			for fi in 4:
				var yk := 322.0 + float(fi) * 19.0
				var xk := 279.0 - float(fi) * 1.5
				draw_line(Vector2(xk + 16.0, yk + 4.0), Vector2(xk, yk), glove_hi, 17.0, true)
				draw_line(Vector2(xk, yk), Vector2(xk - 14.0, yk - 2.0), skin, 14.0, true)
				draw_circle(Vector2(xk - 14.0, yk - 2.0), 6.8, skin)
		elif pose_id == "hand_center_build":
			var scroll := Color("#EFE3C8")
			var scroll_sh := Color("#CDBCA0")
			var band := Color("#3D9E96")
			draw_line(Vector2(256, 396), Vector2(246, 240), scroll_sh, 54.0, true)
			draw_line(Vector2(254, 394), Vector2(244, 238), scroll, 46.0, true)
			draw_line(Vector2(225, 314), Vector2(277, 310), band, 16.0, true)
			_tilted_ellipse(Vector2(244, 238), 23.0, 11.0, -0.06, scroll_sh)
			_tilted_ellipse(Vector2(244, 238), 11.0, 5.5, -0.06, Color("#7A674C"))
			draw_polygon(PackedVector2Array([
				Vector2(222, 394), Vector2(220, 344), Vector2(290, 344), Vector2(294, 394)
			]), [glove_sh])
			draw_circle(Vector2(256, 372), 31.0, glove)
			draw_line(Vector2(226, 366), Vector2(228, 326), glove_hi, 19.0, true)
			draw_line(Vector2(228, 326), Vector2(241, 304), skin, 14.0, true)
			draw_circle(Vector2(241, 304), 7.0, skin)
			for fi in 4:
				var yk := 322.0 + float(fi) * 19.0
				var xk := 279.0 - float(fi) * 1.5
				draw_line(Vector2(xk + 16.0, yk + 4.0), Vector2(xk, yk), glove_hi, 17.0, true)
				draw_line(Vector2(xk, yk), Vector2(xk - 14.0, yk - 2.0), skin, 14.0, true)
				draw_circle(Vector2(xk - 14.0, yk - 2.0), 6.8, skin)
		else:
			var is_lit := (pose_id == "hand_center_torch_on")
			var torch_body := Color("#2D4A5C")
			var torch_hi := Color("#4C7288")
			var torch_dark := Color("#1B303E")
			var cream_trim := Color("#F0E3C7")

			# Torch grip centered horizontally at x = 256, barrel tilted subtly forward/up-left toward crosshair
			var butt := Vector2(266, 404)
			var neck := Vector2(250, 266)
			var head := Vector2(244, 224)
			var lens_c := Vector2(243, 214)
			var axis := (head - butt).normalized()
			var angle_perp := atan2(axis.y, axis.x) + PI * 0.5
			var n_perp := Vector2(-axis.y, axis.x)

			# Ultra-soft continuous radial glow when lit (ZERO ring outlines)
			if is_lit:
				for g in 20:
					var frac := float(g + 1) / 20.0
					var rad := lerpf(94.0, 20.0, frac)
					var alpha := pow(frac, 2.2) * 0.024
					draw_circle(lens_c, rad, Color(1.0, 0.96, 0.75, alpha))

			# Cylindrical grip barrel
			draw_line(butt, neck, torch_dark, 54.0, true)
			draw_line(butt, neck, torch_body, 48.0, true)
			draw_line(butt - n_perp * 9.0, neck - n_perp * 9.0, torch_hi, 16.0, true)

			# Compact smooth flared collar + wide perspective oval lens facing away into depth
			draw_polygon(PackedVector2Array([
				neck + n_perp * 24.0,
				head + n_perp * 35.0,
				head - n_perp * 35.0,
				neck - n_perp * 24.0,
			]), [torch_body])
			draw_polygon(PackedVector2Array([
				neck - n_perp * 6.0,
				head - n_perp * 8.0,
				head - n_perp * 31.0,
				neck - n_perp * 20.0,
			]), [torch_hi])

			# Wide horizontal oval bezel + glowing glass face (rx=36 wide, ry=16 foreshortened!)
			_tilted_ellipse(head, 36.0, 17.5, angle_perp, torch_dark)
			_tilted_ellipse(lens_c + axis * 2.0, 32.0, 15.0, angle_perp, cream_trim)
			var lens_col := Color("#FFF7CB") if is_lit else Color("#D8CEB5")
			_tilted_ellipse(lens_c, 27.0, 12.2, angle_perp, lens_col)
			if is_lit:
				_tilted_ellipse(lens_c, 18.0, 8.2, angle_perp, Color("#FFFFFF"))

			# Cream power button right under thumb
			draw_line(Vector2(252, 294), Vector2(250, 276), cream_trim, 12.0, true)

			# Centered palm wrapping naturally behind the grip
			draw_polygon(PackedVector2Array([
				Vector2(222, 394), Vector2(220, 344), Vector2(290, 344), Vector2(294, 394)
			]), [glove_sh])
			draw_circle(Vector2(256, 372), 31.0, glove)

			# Thumb resting cleanly on left side toward power switch
			draw_line(Vector2(226, 366), Vector2(228, 326), glove_hi, 19.0, true)
			draw_line(Vector2(228, 326), Vector2(241, 304), skin, 14.0, true)
			draw_circle(Vector2(241, 304), 7.0, skin)

			# Right-side curled fingers clasping cleanly around the barrel center
			for fi in 4:
				var yk := 322.0 + float(fi) * 19.0
				var xk := 279.0 - float(fi) * 1.5
				draw_line(Vector2(xk + 16.0, yk + 4.0), Vector2(xk, yk), glove_hi, 17.0, true)
				draw_line(Vector2(xk, yk), Vector2(xk - 14.0, yk - 2.0), skin, 14.0, true)
				draw_circle(Vector2(xk - 14.0, yk - 2.0), 6.8, skin)

	func _tapered_limb(a: Vector2, b: Vector2, r0: float, r1: float, col: Color) -> void:
		var dir := (b - a).normalized()
		var n := Vector2(-dir.y, dir.x)
		draw_polygon(PackedVector2Array([
			a - n * r0, a + n * r0, b + n * r1, b - n * r1
		]), [col])

	func _tilted_ellipse(center: Vector2, rx: float, ry: float, angle: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in 28:
			var t := float(i) * TAU / 28.0
			var lp := Vector2(cos(t) * rx, sin(t) * ry)
			pts.append(center + lp.rotated(angle))
		draw_polygon(pts, [col])


class _HudIconDrawer extends Control:
	var icon_id: String = "icon_hand"

	func _draw() -> void:
		var cream := Color("#F5EFE0")
		var glove := Color("#355B6E")
		var skin := Color("#E8AE85")
		var teal := Color("#46B2AA")
		var coral := Color("#E87454")
		var slate := Color("#294658")

		if icon_id == "icon_hand":
			draw_circle(Vector2(64, 78), 22.0, glove)
			draw_line(Vector2(44, 80), Vector2(32, 60), skin, 11.0, true)
			for fi in 4:
				var x := 44.0 + float(fi) * 13.5
				draw_line(Vector2(x, 66), Vector2(x, 34.0 + absf(float(fi) - 1.5) * 4.0), skin, 10.5, true)
		elif icon_id == "icon_torch":
			draw_line(Vector2(42, 86), Vector2(76, 52), slate, 24.0, true)
			draw_line(Vector2(72, 56), Vector2(88, 40), Color("#4A7185"), 32.0, true)
			draw_circle(Vector2(90, 38), 15.0, cream)
			draw_circle(Vector2(62, 60), 5.0, cream)
		elif icon_id == "icon_o2":
			draw_line(Vector2(64, 34), Vector2(64, 96), teal, 36.0, true)
			draw_circle(Vector2(64, 38), 18.0, teal)
			draw_rect(Rect2(46, 58, 36, 14), cream)
			draw_rect(Rect2(56, 18, 16, 12), slate)
		elif icon_id == "icon_depth":
			draw_line(Vector2(64, 24), Vector2(64, 98), Color("#8AE6DC"), 8.0, true)
			draw_polygon(PackedVector2Array([Vector2(42, 74), Vector2(86, 74), Vector2(64, 104)]), [Color("#8AE6DC")])
			draw_line(Vector2(30, 34), Vector2(98, 34), cream, 6.0, true)
		elif icon_id == "icon_heart":
			draw_circle(Vector2(48, 52), 20.0, coral)
			draw_circle(Vector2(80, 52), 20.0, coral)
			draw_polygon(PackedVector2Array([Vector2(30, 58), Vector2(98, 58), Vector2(64, 100)]), [coral])
		elif icon_id == "icon_wood":
			draw_line(Vector2(28, 92), Vector2(96, 36), Color("#A67346"), 20.0, true)
			draw_line(Vector2(76, 52), Vector2(98, 60), Color("#855732"), 14.0, true)
		elif icon_id == "icon_stone":
			draw_circle(Vector2(62, 62), 26.0, Color("#7A8B92"))
			draw_circle(Vector2(46, 80), 16.0, Color("#8D9DA4"))
			draw_circle(Vector2(82, 78), 18.0, Color("#66767D"))
		elif icon_id == "icon_fiber":
			draw_circle(Vector2(64, 64), 28.0, Color("#DFC48D"))
			draw_circle(Vector2(64, 64), 12.0, Color("#102C3A"))
		elif icon_id == "icon_coconut":
			draw_circle(Vector2(64, 68), 32.0, Color("#669844"))
			draw_circle(Vector2(64, 42), 16.0, cream)
		elif icon_id == "icon_raw_fish":
			draw_circle(Vector2(58, 64), 24.0, Color("#629FB2"))
			draw_polygon(PackedVector2Array([Vector2(78, 64), Vector2(106, 44), Vector2(106, 84)]), [Color("#4B8194")])
		elif icon_id == "icon_cooked_fish":
			draw_polygon(PackedVector2Array([Vector2(24, 72), Vector2(64, 52), Vector2(104, 72), Vector2(64, 94)]), [Color("#4E8E4B")])
			draw_circle(Vector2(60, 62), 22.0, Color("#E49D4C"))
			draw_polygon(PackedVector2Array([Vector2(78, 62), Vector2(104, 46), Vector2(104, 78)]), [Color("#CE8439")])
		elif icon_id == "icon_water":
			draw_rect(Rect2(42, 42, 44, 58), teal)
			draw_circle(Vector2(64, 42), 22.0, teal)
			draw_rect(Rect2(50, 24, 28, 16), cream)
		elif icon_id == "icon_copper":
			draw_rect(Rect2(34, 40, 28, 42), Color("#CC7146"))
			draw_rect(Rect2(54, 56, 42, 32), Color("#DC8254"))
		elif icon_id == "icon_rubber":
			draw_circle(Vector2(64, 64), 32.0, Color("#29414E"))
			draw_circle(Vector2(64, 64), 13.0, Color("#102C3A"))
		elif icon_id == "icon_quartz":
			draw_polygon(PackedVector2Array([Vector2(50, 96), Vector2(64, 24), Vector2(78, 96)]), [Color("#72E5DC")])
			draw_polygon(PackedVector2Array([Vector2(30, 96), Vector2(44, 48), Vector2(56, 96)]), [Color("#4AC6BE")])
		elif icon_id == "icon_coral":
			draw_line(Vector2(64, 96), Vector2(64, 44), coral, 12.0, true)
			draw_line(Vector2(64, 74), Vector2(36, 42), coral, 10.0, true)
			draw_line(Vector2(64, 68), Vector2(92, 42), coral, 10.0, true)
		elif icon_id == "icon_module":
			draw_rect(Rect2(34, 40, 60, 48), Color("#D88556"))
			draw_circle(Vector2(64, 64), 12.0, cream)
		elif icon_id == "icon_core":
			draw_circle(Vector2(64, 64), 30.0, Color("#6BEEDF"))
			draw_circle(Vector2(64, 64), 16.0, Color("#FFF7C8"))
		elif icon_id == "icon_cutter":
			draw_line(Vector2(38, 90), Vector2(74, 54), coral, 22.0, true)
			draw_line(Vector2(74, 54), Vector2(98, 30), Color("#7BEBE2"), 10.0, true)
		elif icon_id == "icon_fins":
			draw_polygon(PackedVector2Array([Vector2(32, 36), Vector2(58, 36), Vector2(62, 98), Vector2(26, 98)]), [teal])
			draw_polygon(PackedVector2Array([Vector2(70, 36), Vector2(96, 36), Vector2(102, 98), Vector2(66, 98)]), [teal])
		elif icon_id == "icon_bag":
			draw_rect(Rect2(36, 38, 56, 62), Color("#A67346"))
			draw_rect(Rect2(44, 46, 40, 20), cream)
		elif icon_id == "icon_build":
			draw_rect(Rect2(34, 42, 60, 44), cream)
			draw_rect(Rect2(56, 42, 16, 44), teal)
		elif icon_id == "icon_hunger":
			draw_circle(Vector2(64, 70), 30.0, cream)
			draw_circle(Vector2(64, 64), 18.0, Color("#E49D4C"))
		elif icon_id == "icon_thirst":
			draw_circle(Vector2(64, 74), 22.0, Color("#63C3DF"))
			draw_polygon(PackedVector2Array([Vector2(44, 68), Vector2(84, 68), Vector2(64, 28)]), [Color("#63C3DF")])
