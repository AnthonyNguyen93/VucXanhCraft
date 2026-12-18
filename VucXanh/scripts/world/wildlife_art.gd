class_name WildlifeArt
extends RefCounted

## Small faceted meshes using the scene's existing colors and terrain lighting.
static func build(species: String) -> MeshInstance3D:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	match species:
		"boar": _boar(surface)
		"deer": _deer(surface)
		"squid": _cephalopod(surface, true)
		"octopus": _cephalopod(surface, false)
		"shark": _shark(surface)
	surface.generate_normals()
	var node := MeshInstance3D.new()
	node.mesh = surface.commit()
	var material := ShaderMaterial.new()
	material.shader = preload("res://assets/shaders/wildlife.gdshader")
	material.set_shader_parameter("gait", {"shark": 1, "squid": 2, "octopus": 3}.get(species, 0))
	node.extra_cull_margin = 0.4
	node.material_override = material
	return node


static func _form(s: SurfaceTool, at: Vector3, scale: Vector3, color: Color) -> void:
	s.set_color(color)
	GouacheMeshes._append_ellipsoid(s, at, scale, 9, 5, 0.08, at.x + at.y)


static func _limb(s: SurfaceTool, a: Vector3, b: Vector3, r0: float, r1: float, color: Color) -> void:
	s.set_color(color)
	GouacheMeshes._append_tapered_limb(s, a, b, r0, r1, 6, true)


static func _fin(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	s.set_color(color)
	GouacheMeshes._tri(s, a, b, c)


static func _boar(s: SurfaceTool) -> void:
	var brown := Color("#865538")
	var dark := Color("#453B34")
	var snout := Color("#8A6954")
	_form(s, Vector3(0.0, 0.61, 0), Vector3(0.65, 0.43, 0.34), brown)
	_form(s, Vector3(0.35, 0.77, 0), Vector3(0.40, 0.32, 0.32), dark)
	_form(s, Vector3(0.53, 0.52, 0), Vector3(0.33, 0.23, 0.24), brown)
	_form(s, Vector3(0.78, 0.47, 0), Vector3(0.23, 0.13, 0.17), snout)
	_form(s, Vector3(0.94, 0.48, 0), Vector3(0.08, 0.10, 0.15), dark)
	_limb(s, Vector3(-0.61, 0.69, 0), Vector3(-0.86, 0.84, 0.08), 0.052, 0.018, dark)
	for side in [-1.0, 1.0]:
		_fin(s, Vector3(0.38, 0.75, side * 0.08), Vector3(0.44, 0.99, side * 0.27), Vector3(0.60, 0.70, side * 0.20), dark)
		_form(s, Vector3(0.65, 0.60, side * 0.20), Vector3(0.027, 0.032, 0.017), Color("#252A23"))
		_limb(s, Vector3(0.77, 0.40, side * 0.11), Vector3(0.84, 0.54, side * 0.19), 0.041, 0.004, Color("#CDBB94"))
		for x in [-0.38, 0.32]:
			_limb(s, Vector3(x, 0.42, side * 0.22), Vector3(x - 0.06, 0.08, side * 0.24), 0.10, 0.052, brown)
			_form(s, Vector3(x - 0.04, 0.055, side * 0.24), Vector3(0.09, 0.07, 0.06), dark)


static func _deer(s: SurfaceTool) -> void:
	var russet := Color("#BC7342")
	var pale := Color("#D2B88B")
	var dark := Color("#564636")
	_form(s, Vector3(-0.06, 0.99, 0), Vector3(0.67, 0.31, 0.25), russet)
	_form(s, Vector3(-0.46, 0.98, 0), Vector3(0.30, 0.25, 0.23), russet.darkened(0.10))
	_limb(s, Vector3(0.35, 1.00, 0), Vector3(0.63, 1.50, 0), 0.23, 0.124, russet)
	_form(s, Vector3(0.70, 1.53, 0), Vector3(0.24, 0.14, 0.14), russet)
	_form(s, Vector3(0.88, 1.48, 0), Vector3(0.15, 0.08, 0.10), pale)
	_form(s, Vector3(1.0, 1.49, 0), Vector3(0.045, 0.054, 0.075), dark)
	_form(s, Vector3(-0.68, 1.08, 0), Vector3(0.18, 0.09, 0.11), pale)
	for side in [-1.0, 1.0]:
		_fin(s, Vector3(0.60, 1.58, side * 0.09), Vector3(0.41, 1.70, side * 0.29), Vector3(0.70, 1.66, side * 0.13), pale)
		_form(s, Vector3(0.77, 1.56, side * 0.128), Vector3(0.035, 0.030, 0.018), dark)
		var antler := Vector3(0.61, 1.79, side * 0.18)
		_limb(s, Vector3(0.61, 1.61, side * 0.09), antler, 0.026, 0.019, pale)
		_limb(s, antler, Vector3(0.48, 1.95, side * 0.23), 0.019, 0.003, pale)
		_limb(s, antler, Vector3(0.69, 1.91, side * 0.21), 0.015, 0.003, pale)
		for i in 5:
			var spot := Vector3(-0.42 + i * 0.14, 1.08 + (i % 2) * 0.07, side * 0.205)
			_form(s, spot, Vector3(0.047, 0.032, 0.033), pale)
		for x in [-0.44, 0.33]:
			var knee := Vector3(x - 0.07, 0.45, side * 0.20)
			_limb(s, Vector3(x, 0.87, side * 0.17), knee, 0.091, 0.047, russet)
			_limb(s, knee, Vector3(x, 0.08, side * 0.20), 0.051, 0.029, pale)
			_form(s, Vector3(x + 0.03, 0.056, side * 0.20), Vector3(0.071, 0.065, 0.045), dark)


static func _cephalopod(s: SurfaceTool, squid: bool) -> void:
	var skin := Color("#E98487") if squid else Color("#B65B93")
	var seen := Color("#EAC19C")
	var mantle := Vector3(-0.25, 0, 0) if squid else Vector3(-0.19, 0.14, 0)
	_form(s, mantle, Vector3(0.61, 0.22, 0.26) if squid else Vector3(0.40, 0.34, 0.37), skin)
	_form(s, Vector3(0.14, -0.036, 0), Vector3(0.23, 0.21, 0.25), skin.lightened(0.09))
	for side in [-1.0, 1.0]:
		_form(s, Vector3(0.24, 0.055, side * 0.215), Vector3(0.081, 0.069, 0.063), seen)
		_form(s, Vector3(0.277, 0.055, side * 0.256), Vector3(0.04, 0.04, 0.029), Color("#302E37"))
		if squid:
			_fin(s, Vector3(-0.83, 0.015, 0), Vector3(-0.63, 0, side * 0.40), Vector3(-0.28, 0, side * 0.18), skin.lightened(0.10))
	for i in (10 if squid else 8):
		var angle := i * TAU / (10.0 if squid else 8.0)
		var a := Vector3(0.15 + cos(angle) * 0.14, -0.15, sin(angle) * 0.14)
		var middle := Vector3(0.65, -0.06 + cos(angle) * 0.14, sin(angle) * 0.16) if squid else Vector3(cos(angle) * 0.55, -0.31, sin(angle) * 0.51)
		var tip := middle + (Vector3(0.43 if i < 2 else 0.23, 0.02, sin(angle) * 0.09) if squid else Vector3(cos(angle) * 0.24, 0.07, sin(angle) * 0.24))
		_limb(s, a, middle, 0.063, 0.041, skin)
		_limb(s, middle, tip, 0.042, 0.012, seen.lerp(skin, 0.55))


static func _shark(s: SurfaceTool) -> void:
	var back := Color("#386789")
	var belly := Color("#DAE5D6")
	_form(s, Vector3(0.1, 0, 0), Vector3(1.26, 0.31, 0.34), back)
	_form(s, Vector3(0.34, -0.151, 0), Vector3(0.99, 0.17, 0.28), belly)
	_form(s, Vector3(1.02, -0.06, 0), Vector3(0.37, 0.18, 0.22), back.lightened(0.13))
	_limb(s, Vector3(-0.88, 0, 0), Vector3(-1.53, 0, 0), 0.21, 0.065, back)
	_fin(s, Vector3(0.30, 0.23, 0), Vector3(-0.39, 0.83, 0), Vector3(-0.48, 0.20, 0), back.darkened(0.12))
	_fin(s, Vector3(-1.41, 0, 0), Vector3(-1.99, 0.58, 0), Vector3(-1.69, -0.12, 0), back)
	_fin(s, Vector3(-1.41, 0, 0), Vector3(-1.88, -0.49, 0), Vector3(-1.68, 0.14, 0), back.darkened(0.12))
	for side in [-1.0, 1.0]:
		_fin(s, Vector3(0.50, -0.10, side * 0.18), Vector3(-0.48, -0.23, side * 0.97), Vector3(-0.30, -0.15, side * 0.24), back)
		for i in 3:
			var gill := Vector3(0.53 + i * 0.075, 0.07, side * (0.32 - i * 0.012))
			_limb(s, gill, gill + Vector3(-0.042, -0.14, 0), 0.016, 0.009, Color("#173A53"))
		_form(s, Vector3(1.02, 0.011, side * 0.19), Vector3(0.047, 0.043, 0.028), Color("#222F37"))
