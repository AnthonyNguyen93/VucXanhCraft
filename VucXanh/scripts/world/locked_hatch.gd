class_name LockedHatch
extends StaticBody3D

## Steel cargo hatch inside HeroShipwreck doorway.
## Blocks physical entry when locked; switches cleanly open when cut with crafted Dive Cutter [5].

const CUT_SECONDS := 2.2
const CUT_DECAY_PER_SEC := 0.9

var is_cut: bool = false
var cut_progress := 0.0
var _spark_material: StandardMaterial3D
var _bubble_material: StandardMaterial3D
var _sparks_mesh: BoxMesh
var required_gear := "dive_cutter"
var _door_mesh: MeshInstance3D
var _door_col: CollisionShape3D
var _lock_mat: ShaderMaterial


func configure(p_cut: bool = false) -> void:
	is_cut = p_cut
	collision_layer = 0 if is_cut else (1 | 8)
	collision_mask = 0

	var frame_mat := load("res://assets/materials/mat_wreck_trim.tres")
	var door_mat := load("res://assets/materials/mat_wreck_bay_dark.tres")

	var sh := load("res://assets/shaders/gouache_surface.gdshader")
	_lock_mat = ShaderMaterial.new()
	_lock_mat.shader = sh
	_lock_mat.set_shader_parameter("lit_color", Color("#EC7D52"))
	_lock_mat.set_shader_parameter("shadow_color", Color("#8E3C26"))
	_lock_mat.set_shader_parameter("grain_tex", load("res://assets/textures/painterly_grain.png"))
	_lock_mat.set_shader_parameter("emission_color", Color("#EC7D52"))
	_lock_mat.set_shader_parameter("emission_strength", 0.55)

	_door_mesh = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.85, 2.24, 0.16)
	_door_mesh.mesh = bm
	_door_mesh.material_override = door_mat
	add_child(_door_mesh)

	for sx in [-0.78, 0.78]:
		var s := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.14, 2.15, 0.22)
		s.mesh = sm
		s.position = Vector3(sx, 0.0, 0.0)
		s.material_override = frame_mat
		_door_mesh.add_child(s)

	var lock_bar := MeshInstance3D.new()
	var lbm := BoxMesh.new()
	lbm.size = Vector3(1.80, 0.24, 0.28)
	lock_bar.mesh = lbm
	lock_bar.material_override = _lock_mat
	_door_mesh.add_child(lock_bar)

	var wheel := MeshInstance3D.new()
	var wm := CylinderMesh.new()
	wm.top_radius = 0.28
	wm.bottom_radius = 0.28
	wm.height = 0.16
	wheel.mesh = wm
	wheel.position = Vector3(0.0, 0.0, -0.16)
	wheel.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	wheel.material_override = _lock_mat
	_door_mesh.add_child(wheel)

	_door_col = CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(2.90, 2.28, 0.34)
	_door_col.shape = bs
	add_child(_door_col)

	set_cut_open(is_cut)


func set_cut_open(open_now: bool) -> void:
	is_cut = open_now
	cut_progress = 0.0
	visible = not is_cut
	collision_layer = 0 if is_cut else (1 | 8)
	if _door_col != null:
		_door_col.set_deferred("disabled", is_cut)


func get_prompt_text(has_cutter: bool, cutter_selected: bool) -> String:
	if is_cut:
		return ""
	if required_gear == "inside":
		return "[E] Chốt thoát hiểm · Mở từ trong khoang"
	var tool := "Máy cắt nhiệt" if required_gear == "thermal_cutter" else "Máy cắt"
	if not has_cutter:
		return "Cần %s tại Bàn chế tạo" % tool
	if not cutter_selected:
		return "[5] Chọn %s để mở cửa khoang" % tool
	return "Giữ [E] hoặc chuột trái để cắt khoang · %s" % tool


func emit_cut_sparks(at: Vector3, submerged: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if _spark_material == null:
		_spark_material = StandardMaterial3D.new()
		_spark_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_spark_material.albedo_color = Color("#FFC078")
		_bubble_material = _spark_material.duplicate() as StandardMaterial3D
		_bubble_material.albedo_color = Color("#A4E2D6")
		_sparks_mesh = BoxMesh.new()
		_sparks_mesh.size = Vector3(0.035, 0.07, 0.035)
	for i in (5 if submerged else 4):
		var spark := MeshInstance3D.new()
		spark.mesh = _sparks_mesh
		spark.material_override = _bubble_material if i == 4 else _spark_material
		spark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		get_parent().add_child(spark)
		spark.global_position = at
		var direction := Vector3(randf_range(-0.26, 0.26), randf_range(-0.20, 0.33), randf_range(-0.26, 0.26))
		if i == 4:
			direction.y = 0.44
		var tween := spark.create_tween().set_parallel()
		tween.tween_property(spark, "global_position", at + direction, 0.23)
		tween.tween_property(spark, "scale", Vector3.ZERO, 0.23)
		tween.chain().tween_callback(spark.queue_free)
