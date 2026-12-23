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
	# Dot 9 (cover art): unmistakable shark silhouette - torpedo body,
	# white belly, tall triangular dorsal fin, asymmetric tail, long
	# pectorals, open jaw line with teeth, gill slits and dark eyes.
	# Visual only; speed/damage/health in WildlifeAnimal are untouched.
	var back := Color("#2F5D7C")
	var belly := Color("#F2F5EE")
	var dark := Color("#173A53")
	_form(s, Vector3(0.05, 0.02, 0), Vector3(1.34, 0.34, 0.36), back)
	_form(s, Vector3(0.30, -0.17, 0), Vector3(1.05, 0.18, 0.29), belly)
	_form(s, Vector3(1.08, -0.04, 0), Vector3(0.42, 0.20, 0.24), back.lightened(0.10))
	# Pointed snout + lower jaw, slightly open.
	_form(s, Vector3(1.42, -0.02, 0), Vector3(0.22, 0.13, 0.17), back.lightened(0.16))
	_form(s, Vector3(1.28, -0.24, 0), Vector3(0.34, 0.09, 0.18), belly)
	_limb(s, Vector3(-0.92, 0.02, 0), Vector3(-1.62, 0.03, 0), 0.20, 0.055, back)
	# Tall dorsal fin, second dorsal + anal fin near the tail.
	_fin(s, Vector3(0.38, 0.24, 0), Vector3(-0.34, 1.02, 0), Vector3(-0.56, 0.20, 0), back.darkened(0.14))
	_fin(s, Vector3(-0.98, 0.16, 0), Vector3(-1.28, 0.44, 0), Vector3(-1.36, 0.12, 0), back.darkened(0.10))
	_fin(s, Vector3(-1.02, -0.14, 0), Vector3(-1.34, -0.40, 0), Vector3(-1.40, -0.08, 0), back.darkened(0.10))
	# Asymmetric tail: long upper lobe, shorter lower lobe, as on the cover.
	_fin(s, Vector3(-1.52, 0.03, 0), Vector3(-2.22, 0.74, 0), Vector3(-1.84, -0.08, 0), back)
	_fin(s, Vector3(-1.52, 0.03, 0), Vector3(-2.02, -0.56, 0), Vector3(-1.82, 0.16, 0), back.darkened(0.12))
	for side in [-1.0, 1.0]:
		# Long swept pectoral fins.
		_fin(s, Vector3(0.56, -0.12, side * 0.18), Vector3(-0.62, -0.34, side * 1.12), Vector3(-0.34, -0.18, side * 0.24), back)
		_fin(s, Vector3(-0.72, -0.20, side * 0.16), Vector3(-1.18, -0.38, side * 0.52), Vector3(-1.08, -0.16, side * 0.18), back.darkened(0.08))
		# Five gill slits.
		for i in 5:
			var gill := Vector3(0.62 + i * 0.07, 0.10, side * (0.335 - i * 0.012))
			_limb(s, gill, gill + Vector3(-0.05, -0.20, 0), 0.017, 0.009, dark)
		# Mouth line curving back from the snout + white teeth triangles.
		_limb(s, Vector3(1.52, -0.13, side * 0.10), Vector3(1.02, -0.20, side * 0.20), 0.020, 0.014, dark)
		for i in 5:
			var tooth_x := 1.46 - i * 0.10
			_fin(s, Vector3(tooth_x, -0.15, side * 0.13), Vector3(tooth_x - 0.035, -0.24, side * 0.13),
				Vector3(tooth_x - 0.07, -0.15, side * 0.13), Color("#FFFFFF"))
		# Eye with a pale brow ridge so the head reads at distance.
		_form(s, Vector3(1.10, 0.05, side * 0.21), Vector3(0.052, 0.048, 0.030), Color("#10181F"))
		_limb(s, Vector3(1.20, 0.13, side * 0.20), Vector3(0.98, 0.15, side * 0.22), 0.020, 0.014, back.lightened(0.28))
		# Lateral line along the flank.
		_limb(s, Vector3(0.72, 0.02, side * 0.355), Vector3(-1.30, 0.05, side * 0.10), 0.012, 0.008, back.lightened(0.30))
