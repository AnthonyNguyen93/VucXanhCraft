class_name GouacheMeshes
extends RefCounted

static var _island_frond: ArrayMesh
static var _reef_fish: ArrayMesh
static var _branching_coral: ArrayMesh

## Smooth procedural ArrayMesh builders crafted for VỰC XANH's simplified gouache aesthetic.


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, uva: Vector2 = Vector2.ZERO, uvb: Vector2 = Vector2.ZERO, uvc: Vector2 = Vector2.ZERO) -> void:
	st.set_uv(uva)
	st.add_vertex(a)
	st.set_uv(uvb)
	st.add_vertex(b)
	st.set_uv(uvc)
	st.add_vertex(c)


static func _append_ellipsoid(st: SurfaceTool, center: Vector3, radii: Vector3, segs: int = 12, rings: int = 7, warp: float = 0.0, seed_f: float = 0.0) -> void:
	var grid: Array = []
	for r in rings + 1:
		var v := float(r) / float(rings)
		var phi := v * PI
		var row: Array[Vector3] = []
		for s in segs + 1:
			var u := float(s) / float(segs)
			var theta := u * TAU
			var d := Vector3(sin(phi) * cos(theta), cos(phi), sin(phi) * sin(theta))
			var n := 1.0
			if warp > 0.0:
				n += warp * (sin(theta * 2.0 + phi * 3.0 + seed_f) * 0.5 + cos(theta * 3.0 - phi * 2.0) * 0.5)
			row.append(center + Vector3(d.x * radii.x, d.y * radii.y, d.z * radii.z) * n)
		grid.append(row)
	for r in rings:
		var r0: Array = grid[r]
		var r1: Array = grid[r + 1]
		for s in segs:
			_tri(st, r0[s], r1[s], r1[s + 1], Vector2(float(s) / segs, float(r) / rings), Vector2(float(s) / segs, float(r + 1) / rings), Vector2(float(s + 1) / segs, float(r + 1) / rings))
			_tri(st, r0[s], r1[s + 1], r0[s + 1], Vector2(float(s) / segs, float(r) / rings), Vector2(float(s + 1) / segs, float(r + 1) / rings), Vector2(float(s + 1) / segs, float(r) / rings))


static func _append_tapered_limb(st: SurfaceTool, a: Vector3, b: Vector3, r0: float, r1: float, sides: int = 10, close_ends: bool = false) -> void:
	var axis := (b - a)
	var len_v := axis.length()
	if len_v < 0.001:
		return
	axis /= len_v
	var ref := Vector3.UP if absf(axis.y) < 0.92 else Vector3.RIGHT
	var tx := axis.cross(ref).normalized()
	var tz := axis.cross(tx).normalized()
	var ring_a: Array[Vector3] = []
	var ring_b: Array[Vector3] = []
	for s in sides + 1:
		var ang := float(s) * TAU / float(sides)
		var dir := tx * cos(ang) + tz * sin(ang)
		ring_a.append(a + dir * r0)
		ring_b.append(b + dir * r1)
	for s in sides:
		_tri(st, ring_a[s], ring_b[s], ring_b[s + 1], Vector2(float(s) / sides, 0.0), Vector2(float(s) / sides, 1.0), Vector2(float(s + 1) / sides, 1.0))
		_tri(st, ring_a[s], ring_b[s + 1], ring_a[s + 1], Vector2(float(s) / sides, 0.0), Vector2(float(s + 1) / sides, 1.0), Vector2(float(s + 1) / sides, 0.0))
		# Each cap uses this limb's own ring. There is no shared fan between branches.
		if close_ends:
			_tri(st, a, ring_a[s], ring_a[s + 1])
			_tri(st, b, ring_b[s + 1], ring_b[s])


static func build_coastal_boulder(variant: int = 1) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var s := float(variant) * 1.7
	_append_ellipsoid(st, Vector3(0.0, 0.25, 0.0), Vector3(1.15, 0.72, 0.95), 14, 8, 0.14, s)
	_append_ellipsoid(st, Vector3(0.55, 0.14, 0.35), Vector3(0.72, 0.46, 0.62), 12, 6, 0.12, s + 2.1)
	st.generate_normals()
	return st.commit()


static func build_island_silhouette(variant: int = 1) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var s := float(variant) * 2.3
	_append_ellipsoid(st, Vector3(0.0, 0.0, 0.0), Vector3(1.1, 0.85, 1.25), 16, 8, 0.12, s)
	_append_ellipsoid(st, Vector3(0.15, 0.28, -0.45), Vector3(0.75, 0.95, 0.75), 14, 7, 0.10, s + 1.1)
	st.generate_normals()
	return st.commit()


static func build_soft_cloud() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_ellipsoid(st, Vector3(0.0, 0.0, 0.0), Vector3(1.0, 0.44, 1.8), 12, 6, 0.05, 0.3)
	_append_ellipsoid(st, Vector3(-0.1, 0.26, -0.35), Vector3(0.8, 0.46, 0.95), 12, 6, 0.04, 1.2)
	_append_ellipsoid(st, Vector3(0.1, 0.20, 0.75), Vector3(0.7, 0.36, 0.80), 12, 6, 0.04, 2.4)
	st.generate_normals()
	return st.commit()


static func build_palm_frond() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 9
	var L := 3.1
	for i in segs:
		var t0 := float(i) / float(segs)
		var t1 := float(i + 1) / float(segs)
		var x0 := t0 * L
		var x1 := t1 * L
		var y0 := sin(t0 * PI * 0.72) * 0.42 - pow(t0, 2.2) * 1.15
		var y1 := sin(t1 * PI * 0.72) * 0.42 - pow(t1, 2.2) * 1.15
		var w0 := sin(t0 * PI) * 0.56 + 0.05
		var w1 := sin(t1 * PI) * 0.56 + 0.04
		var d0 := -0.09 * w0
		var d1 := -0.09 * w1
		var c0 := Vector3(x0, y0 + 0.04, 0.0)
		var c1 := Vector3(x1, y1 + 0.04, 0.0)
		var l0 := Vector3(x0, y0 + d0, -w0)
		var l1 := Vector3(x1, y1 + d1, -w1)
		var r0 := Vector3(x0, y0 + d0, w0)
		var r1 := Vector3(x1, y1 + d1, w1)
		_tri(st, c0, l0, l1, Vector2(0.5, t0), Vector2(0.0, t0), Vector2(0.0, t1))
		_tri(st, c0, l1, c1, Vector2(0.5, t0), Vector2(0.0, t1), Vector2(0.5, t1))
		_tri(st, c0, r1, r0, Vector2(0.5, t0), Vector2(1.0, t1), Vector2(1.0, t0))
		_tri(st, c0, c1, r1, Vector2(0.5, t0), Vector2(0.5, t1), Vector2(1.0, t1))
	st.generate_normals()
	return st.commit()


static func build_leaf_cluster() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_ellipsoid(st, Vector3(0.0, 0.34, 0.0), Vector3(0.95, 0.52, 0.85), 12, 6, 0.14, 0.5)
	_append_ellipsoid(st, Vector3(-0.55, 0.24, 0.25), Vector3(0.58, 0.36, 0.55), 10, 5, 0.12, 1.9)
	_append_ellipsoid(st, Vector3(0.52, 0.22, -0.22), Vector3(0.55, 0.34, 0.52), 10, 5, 0.12, 3.1)
	st.generate_normals()
	return st.commit()


static func build_hibiscus() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var a := float(i) * TAU / 5.0
		var dir := Vector3(cos(a), 0.18, sin(a)).normalized()
		_append_ellipsoid(st, dir * 0.14, Vector3(0.13, 0.04, 0.11), 8, 4, 0.04, float(i))
	st.generate_normals()
	return st.commit()


static func build_draped_awning(w: float = 6.2, d: float = 4.4) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gx := 12
	var gz := 10
	var verts: Array = []
	for ix in gx + 1:
		var u := float(ix) / float(gx)
		var row: Array[Vector3] = []
		for iz in gz + 1:
			var v := float(iz) / float(gz)
			var x := (u - 0.5) * w
			var z := (v - 0.5) * d
			# Slight shelter pitch toward sea/front + soft cloth drape sag in center
			var slope_y := (1.0 - v) * 0.32
			var sag := -sin(u * PI) * sin(v * PI) * 0.22 - absf(sin(u * PI * 2.0)) * (1.0 - absf(v - 0.5) * 2.0) * 0.04
			row.append(Vector3(x, slope_y + sag, z))
		verts.append(row)
	for ix in gx:
		for iz in gz:
			var p00: Vector3 = verts[ix][iz]
			var p10: Vector3 = verts[ix + 1][iz]
			var p01: Vector3 = verts[ix][iz + 1]
			var p11: Vector3 = verts[ix + 1][iz + 1]
			_tri(st, p00, p10, p11, Vector2(float(ix) / gx, float(iz) / gz), Vector2(float(ix + 1) / gx, float(iz) / gz), Vector2(float(ix + 1) / gx, float(iz + 1) / gz))
			_tri(st, p00, p11, p01, Vector2(float(ix) / gx, float(iz) / gz), Vector2(float(ix + 1) / gx, float(iz + 1) / gz), Vector2(float(ix) / gx, float(iz + 1) / gz))
	st.generate_normals()
	return st.commit()


static func build_curved_chest_lid() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_ellipsoid(st, Vector3(0.0, 0.0, 0.0), Vector3(0.56, 0.24, 0.36), 12, 6, 0.0, 0.0)
	st.generate_normals()
	return st.commit()


static func build_rock_arch() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var arch_pts := 24
	var half_span := 5.6
	var arch_h := 6.0
	var sides := 14
	var centers: Array[Vector3] = []
	for i in arch_pts + 1:
		var t := float(i) / float(arch_pts)
		var sx := sin(t * TAU) * 0.45 + cos(t * PI * 3.0) * 0.16
		var sy := sin(t * PI) * arch_h + sin(t * PI * 3.0) * 0.22 - 0.16 * pow(sin(t * PI), 2.0)
		centers.append(Vector3(sx, sy, -cos(t * PI) * half_span))
	var rings: Array = []
	for i in arch_pts + 1:
		var t := float(i) / float(arch_pts)
		var c := centers[i]
		var prev_c := centers[maxi(0, i - 1)]
		var next_c := centers[mini(arch_pts, i + 1)]
		var tang := (next_c - prev_c).normalized()
		var side_v := tang.cross(Vector3.RIGHT)
		if side_v.length_squared() < 0.01:
			side_v = Vector3.UP
		side_v = side_v.normalized()
		var bin := tang.cross(side_v).normalized()
		var pier_w := 1.0 - sin(t * PI)
		var rx := lerpf(1.25, 2.50, pier_w) * (1.0 + 0.12 * cos(t * PI * 5.0))
		var ry := lerpf(1.42, 2.15, pier_w) * (1.0 + 0.10 * sin(t * PI * 4.0 + 0.7))
		var ring: Array[Vector3] = []
		for s in sides:
			var a := float(s) * TAU / float(sides)
			var lump := 1.0 + 0.16 * sin(a * 2.0 + t * 7.0) + 0.09 * cos(a * 3.0 - t * 9.0)
			ring.append(c + (bin * cos(a) * rx + side_v * sin(a) * ry) * lump)
		rings.append(ring)
	for i in arch_pts:
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		for s in sides:
			var ns := (s + 1) % sides
			_tri(st, r0[s], r0[ns], r1[ns], Vector2(float(i) / arch_pts, float(s) / sides), Vector2(float(i) / arch_pts, float(s + 1) / sides), Vector2(float(i + 1) / arch_pts, float(s + 1) / sides))
			_tri(st, r0[s], r1[ns], r1[s], Vector2(float(i) / arch_pts, float(s) / sides), Vector2(float(i + 1) / arch_pts, float(s + 1) / sides), Vector2(float(i + 1) / arch_pts, float(s) / sides))
	_append_ellipsoid(st, Vector3(-0.35, 0.35, -half_span - 0.8), Vector3(2.8, 1.55, 2.2), 10, 6, 0.12, 1.0)
	_append_ellipsoid(st, Vector3(0.42, 0.35, half_span + 0.75), Vector3(2.7, 1.50, 2.1), 10, 6, 0.12, 2.5)
	st.generate_normals()
	return st.commit()


static func build_coral_fan() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var limbs := [
		[Vector3(0, 0, 0), Vector3(0, 0.58, 0), 0.11, 0.07],
		[Vector3(0, 0.24, 0), Vector3(0.32, 0.80, 0.08), 0.085, 0.052],
		[Vector3(0, 0.30, 0), Vector3(-0.30, 0.84, -0.06), 0.085, 0.052],
		[Vector3(0.04, 0.36, 0.03), Vector3(0.08, 0.88, 0.30), 0.075, 0.046],
		[Vector3(-0.04, 0.32, -0.03), Vector3(-0.08, 0.78, -0.26), 0.075, 0.046],
	]
	for b in limbs:
		_append_tapered_limb(st, b[0], b[1], float(b[2]), float(b[3]), 10, true)
		_append_ellipsoid(st, b[1], Vector3.ONE * float(b[3]) * 1.15, 8, 4)
	st.generate_normals()
	return st.commit()


static func build_coral_cluster() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var limbs := [
		[Vector3(0.0, 0.0, 0.0), Vector3(-0.08, 0.74, 0.04), 0.14, 0.082],
		[Vector3(-0.04, 0.28, 0.02), Vector3(-0.44, 0.94, 0.16), 0.095, 0.056],
		[Vector3(0.03, 0.34, -0.02), Vector3(0.36, 0.88, -0.14), 0.098, 0.058],
		[Vector3(0.18, 0.0, 0.12), Vector3(0.46, 0.56, 0.30), 0.105, 0.062],
		[Vector3(-0.20, 0.0, -0.10), Vector3(-0.34, 0.52, -0.32), 0.100, 0.058],
	]
	for b in limbs:
		_append_tapered_limb(st, b[0], b[1], float(b[2]), float(b[3]), 10)
		_append_ellipsoid(st, b[1], Vector3(b[3] * 1.18, b[3] * 1.12, b[3] * 1.18), 8, 4)
	_append_ellipsoid(st, Vector3(0.0, 0.06, 0.0), Vector3(0.28, 0.14, 0.24), 10, 5)
	st.generate_normals()
	return st.commit()


static func build_kelp_ribbon() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h_segs := 14
	var H := 3.5
	for i in h_segs:
		var t0 := float(i) / float(h_segs)
		var t1 := float(i + 1) / float(h_segs)
		var y0 := t0 * H
		var y1 := t1 * H
		var x0 := sin(t0 * TAU * 1.2) * 0.22
		var x1 := sin(t1 * TAU * 1.2) * 0.22
		var w0 := (0.28 + 0.12 * sin(t0 * PI * 3.0)) * sin(clampf(t0 * 1.1, 0.12, 0.96) * PI)
		var w1 := (0.28 + 0.12 * sin(t1 * PI * 3.0)) * sin(clampf(t1 * 1.1, 0.12, 0.96) * PI)
		_tri(st, Vector3(x0 - w0, y0, 0.0), Vector3(x0 + w0, y0, 0.0), Vector3(x1 + w1, y1, 0.0))
		_tri(st, Vector3(x0 - w0, y0, 0.0), Vector3(x1 + w1, y1, 0.0), Vector3(x1 - w1, y1, 0.0))
	st.generate_normals()
	return st.commit()


static func build_fish() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_ellipsoid(st, Vector3.ZERO, Vector3(0.32, 0.13, 0.09), 12, 6)
	_tri(st, Vector3(0.26, 0.0, 0.0), Vector3(0.46, 0.14, 0.0), Vector3(0.42, 0.0, 0.0))
	_tri(st, Vector3(0.26, 0.0, 0.0), Vector3(0.42, 0.0, 0.0), Vector3(0.46, -0.14, 0.0))
	_tri(st, Vector3(-0.05, 0.11, 0.0), Vector3(0.12, 0.20, 0.0), Vector3(0.15, 0.09, 0.0))
	st.generate_normals()
	return st.commit()


static func island_frond() -> ArrayMesh:
	if _island_frond != null:
		return _island_frond
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_tapered_limb(surface, Vector3.ZERO, Vector3(1.35, 0.33, 0.0), 0.036, 0.025, 5)
	_append_tapered_limb(surface, Vector3(1.35, 0.33, 0.0), Vector3(2.52, -0.09, 0.0), 0.025, 0.006, 5)
	for i in 10:
		var t := (float(i) + 1.0) / 11.0
		var crown_y := sin(t * PI) * 0.36 - t * t * 0.10
		var spread := sin(t * PI) * 0.56 + 0.03
		var stem := Vector3(t * 2.5, crown_y, 0.0)
		for side in [-1.0, 1.0]:
			var tip := stem + Vector3(0.40 - t * 0.12, -0.18 - t * 0.14, spread * side)
			var ridge := stem.lerp(tip, 0.53) + Vector3(0.014, 0.045, 0.0)
			var front := ridge + Vector3(0.15 - t * 0.06, -0.045, 0.0)
			var back := ridge - Vector3(0.12 - t * 0.05, 0.045, 0.0)
			_tri(surface, stem, ridge, front)
			_tri(surface, front, ridge, tip)
			_tri(surface, ridge, stem, back)
			_tri(surface, ridge, back, tip)
	surface.generate_normals()
	_island_frond = surface.commit()
	return _island_frond


static func lateen_sail() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	var top := Vector3(0, 3.0, 0)
	var foot := Vector3(0, 0.96, 0.0)
	var clew := Vector3(0.23, 0.85, 1.45)
	var belly := Vector3(0.39, 1.56, 0.50)
	var uv := Vector2(0.45, 0.59)
	_tri(surface, top, foot, belly, Vector2.ZERO, Vector2.DOWN, uv)
	_tri(surface, foot, clew, belly, Vector2.DOWN, Vector2.ONE, uv)
	_tri(surface, clew, top, belly, Vector2.ONE, Vector2.ZERO, uv)
	_tri(surface, top, Vector3(-0.1, 1.12, -1.36), Vector3(0, 1.20, -0.09),
		Vector2.ZERO, Vector2.DOWN, Vector2(0.28, 1.0))
	surface.generate_normals()
	return surface.commit()


static func table_coral() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for i in 7:
		var radius := 0.44 - i * 0.032
		var tip := Vector3(0.26, 0.14 + i * 0.085, 0).rotated(Vector3.UP, i * 2.4)
		_append_tapered_limb(surface, Vector3.ZERO, tip, 0.12, 0.06, 6)
		_append_ellipsoid(surface, tip, Vector3(radius, 0.065, radius), 10, 4, 0.15, i)
	surface.generate_normals()
	return surface.commit()


static func branching_coral() -> ArrayMesh:
	if _branching_coral != null:
		return _branching_coral
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stalk := Vector3(0.0, 0.54, 0.0)
	_append_tapered_limb(surface, Vector3.ZERO, stalk, 0.094, 0.052, 7, true)
	for i in 5:
		var angle := float(i) * TAU / 5.0
		var outward := Vector3(cos(angle), 0.0, sin(angle))
		var joint := stalk * (0.36 + float(i % 3) * 0.12)
		var knee := outward * 0.28 + Vector3.UP * (0.44 + float(i % 2) * 0.13)
		var end := knee + outward * 0.19 + Vector3.UP * 0.30
		_append_tapered_limb(surface, joint, knee, 0.051, 0.035, 7, true)
		_append_tapered_limb(surface, knee, end, 0.037, 0.020, 6, true)
		var fork := knee + outward.rotated(Vector3.UP, 0.70) * 0.24 + Vector3.UP * 0.16
		_append_tapered_limb(surface, knee.lerp(end, 0.30), fork, 0.023, 0.011, 6, true)
		_append_ellipsoid(surface, knee, Vector3.ONE * 0.038, 6, 4)
		_append_ellipsoid(surface, end, Vector3.ONE * 0.025, 6, 4)
	_append_tapered_limb(surface, stalk, Vector3(0.07, 1.02, 0.02), 0.054, 0.020, 7, true)
	surface.generate_normals()
	_branching_coral = surface.commit()
	return _branching_coral


static func reef_fish() -> ArrayMesh:
	if _reef_fish != null:
		return _reef_fish
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_color(Color("#88B7B3"))
	_append_ellipsoid(surface, Vector3.ZERO, Vector3(0.32, 0.125, 0.082), 10, 6)
	surface.set_color(Color("#5F918C"))
	_append_ellipsoid(surface, Vector3(0.01, 0.057, 0.0), Vector3(0.27, 0.067, 0.064), 10, 5)
	surface.set_color(Color("#CFB77A"))
	_tri(surface, Vector3(0.25, 0.0, 0.0), Vector3(0.48, 0.13, 0.0), Vector3(0.45, 0.0, 0.035))
	_tri(surface, Vector3(0.25, 0.0, 0.0), Vector3(0.45, 0.0, 0.035), Vector3(0.48, -0.13, 0.0))
	_tri(surface, Vector3(-0.09, 0.10, 0.0), Vector3(0.05, 0.19, 0.0), Vector3(0.18, 0.085, 0.0))
	for side in [-1.0, 1.0]:
		surface.set_color(Color("#DCE6CE"))
		_append_ellipsoid(surface, Vector3(-0.135, -0.024, side * 0.061), Vector3(0.13, 0.017, 0.020), 8, 4)
		surface.set_color(Color("#263C43"))
		_append_ellipsoid(surface, Vector3(-0.23, 0.035, side * 0.056), Vector3(0.021, 0.025, 0.014), 7, 4)
	surface.generate_normals()
	_reef_fish = surface.commit()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.78
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_reef_fish.surface_set_material(0, material)
	return _reef_fish


static func build_raft_hull(length: float = 4.4, half_beam: float = 1.05, depth: float = 0.85) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stations := [
		{"x": -length * 0.54, "w": 0.0, "keel": 0.14 * depth, "sheer": 1.04 * depth},
		{"x": -length * 0.24, "w": 0.72 * half_beam, "keel": -0.30 * depth, "sheer": 0.84 * depth},
		{"x": length * 0.14, "w": 1.00 * half_beam, "keel": -0.35 * depth, "sheer": 0.80 * depth},
		{"x": length * 0.48, "w": 0.82 * half_beam, "keel": -0.26 * depth, "sheer": 0.86 * depth},
	]
	for i in range(stations.size() - 1):
		var a: Dictionary = stations[i]
		var b: Dictionary = stations[i + 1]
		var ak := Vector3(a["x"], a["keel"], 0.0)
		var acl := Vector3(a["x"], a["keel"] + 0.20 * depth, -a["w"] * 0.72)
		var acr := Vector3(a["x"], a["keel"] + 0.20 * depth, a["w"] * 0.72)
		var asl := Vector3(a["x"], a["sheer"], -a["w"])
		var asr := Vector3(a["x"], a["sheer"], a["w"])
		var bk := Vector3(b["x"], b["keel"], 0.0)
		var bcl := Vector3(b["x"], b["keel"] + 0.20 * depth, -b["w"] * 0.72)
		var bcr := Vector3(b["x"], b["keel"] + 0.20 * depth, b["w"] * 0.72)
		var bsl := Vector3(b["x"], b["sheer"], -b["w"])
		var bsr := Vector3(b["x"], b["sheer"], b["w"])
		var u0 := float(i) * 0.65
		var u1 := float(i + 1) * 0.65
		_tri(st, ak, bcl, acl, Vector2(u0, 0.0), Vector2(u1, 0.4), Vector2(u0, 0.4))
		_tri(st, ak, bk, bcl, Vector2(u0, 0.0), Vector2(u1, 0.0), Vector2(u1, 0.4))
		_tri(st, acl, bsl, asl, Vector2(u0, 0.4), Vector2(u1, 1.0), Vector2(u0, 1.0))
		_tri(st, acl, bcl, bsl, Vector2(u0, 0.4), Vector2(u1, 0.4), Vector2(u1, 1.0))
		_tri(st, ak, acr, bcr, Vector2(u0, 0.0), Vector2(u0, 0.4), Vector2(u1, 0.4))
		_tri(st, ak, bcr, bk, Vector2(u0, 0.0), Vector2(u1, 0.4), Vector2(u1, 0.0))
		_tri(st, acr, asr, bsr, Vector2(u0, 0.4), Vector2(u0, 1.0), Vector2(u1, 1.0))
		_tri(st, acr, bsr, bcr, Vector2(u0, 0.4), Vector2(u1, 1.0), Vector2(u1, 0.4))
	st.generate_normals()
	return st.commit()


static func build_wreck_hull(length: float = 15.8, half_beam: float = 2.85, depth: float = 2.45) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Explicit port-side doorway cutout across station span i == 2 so the dark cargo bay opening is unmistakable
	var stations := [
		{"x": -length * 0.54, "w": 0.0, "keel": 0.16 * depth, "sheer": 1.12 * depth},
		{"x": -length * 0.34, "w": 0.66 * half_beam, "keel": -0.34 * depth, "sheer": 0.94 * depth},
		{"x": -length * 0.14, "w": 0.96 * half_beam, "keel": -0.40 * depth, "sheer": 0.86 * depth},
		{"x": length * 0.08, "w": 1.00 * half_beam, "keel": -0.40 * depth, "sheer": 0.84 * depth},
		{"x": length * 0.30, "w": 0.98 * half_beam, "keel": -0.38 * depth, "sheer": 0.84 * depth},
		{"x": length * 0.48, "w": 0.86 * half_beam, "keel": -0.30 * depth, "sheer": 0.88 * depth},
	]
	for i in range(stations.size() - 1):
		var a: Dictionary = stations[i]
		var b: Dictionary = stations[i + 1]
		var u0 := float(i) * 0.65
		var u1 := float(i + 1) * 0.65
		var ak := Vector3(a["x"], a["keel"], 0.0)
		var acl := Vector3(a["x"], a["keel"] + 0.20 * depth, -a["w"] * 0.72)
		var acr := Vector3(a["x"], a["keel"] + 0.20 * depth, a["w"] * 0.72)
		var asl := Vector3(a["x"], a["sheer"], -a["w"])
		var asr := Vector3(a["x"], a["sheer"], a["w"])
		var bk := Vector3(b["x"], b["keel"], 0.0)
		var bcl := Vector3(b["x"], b["keel"] + 0.20 * depth, -b["w"] * 0.72)
		var bcr := Vector3(b["x"], b["keel"] + 0.20 * depth, b["w"] * 0.72)
		var bsl := Vector3(b["x"], b["sheer"], -b["w"])
		var bsr := Vector3(b["x"], b["sheer"], b["w"])

		_tri(st, ak, bcl, acl, Vector2(u0, 0.0), Vector2(u1, 0.4), Vector2(u0, 0.4))
		_tri(st, ak, bk, bcl, Vector2(u0, 0.0), Vector2(u1, 0.0), Vector2(u1, 0.4))
		if i != 2:
			_tri(st, acl, bsl, asl, Vector2(u0, 0.4), Vector2(u1, 1.0), Vector2(u0, 1.0))
			_tri(st, acl, bcl, bsl, Vector2(u0, 0.4), Vector2(u1, 0.4), Vector2(u1, 1.0))
		_tri(st, ak, acr, bcr, Vector2(u0, 0.0), Vector2(u0, 0.4), Vector2(u1, 0.4))
		_tri(st, ak, bcr, bk, Vector2(u0, 0.0), Vector2(u1, 0.4), Vector2(u1, 0.0))
		_tri(st, acr, asr, bsr, Vector2(u0, 0.4), Vector2(u0, 1.0), Vector2(u1, 1.0))
		_tri(st, acr, bsr, bcr, Vector2(u0, 0.4), Vector2(u1, 1.0), Vector2(u1, 0.4))
	# Stern transom
	var st_last: Dictionary = stations[stations.size() - 1]
	var sx: float = st_last["x"]
	var sw: float = st_last["w"]
	var sk: float = st_last["keel"]
	var ss: float = st_last["sheer"]
	_tri(st, Vector3(sx, sk, 0.0), Vector3(sx, ss, -sw), Vector3(sx, ss, sw), Vector2(0.5, 0), Vector2(0, 1), Vector2(1, 1))
	st.generate_normals()
	return st.commit()
