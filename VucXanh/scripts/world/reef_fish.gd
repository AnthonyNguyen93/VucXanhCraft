class_name ReefFish
extends AnimatableBody3D

const HIT_LAYER := 16
const FLEE_DISTANCE := 3.1
const RESPAWN_SECONDS := 35.0

var home: Vector3
var phase: float
var _velocity := Vector3.ZERO
var _respawn_left := 0.0


func configure(at: Vector3, size: float, offset: float) -> void:
	home = at
	phase = offset
	position = home
	sync_to_physics = false
	collision_layer = HIT_LAYER
	collision_mask = 0
	var model := MeshInstance3D.new()
	model.mesh = GouacheMeshes.reef_fish()
	model.scale = Vector3.ONE * size
	add_child(model)
	var hitbox := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.38 * size
	hitbox.shape = shape
	add_child(hitbox)


func reset() -> void:
	_respawn_left = 0.0
	_velocity = Vector3.ZERO
	position = home
	show()
	collision_layer = HIT_LAYER


func catch_fish() -> void:
	_respawn_left = RESPAWN_SECONDS
	hide()
	collision_layer = 0


func step(dt: float, time: float, diver_eye: Vector3, detect_diver: bool, seabed_y: float) -> void:
	if not visible:
		_respawn_left = maxf(0.0, _respawn_left - dt)
		if _respawn_left <= 0.0 and home.distance_to(diver_eye) > FLEE_DISTANCE:
			reset()
		return

	var angle := phase + time * 0.65
	var patrol := home + Vector3(cos(angle) * 1.8, sin(angle * 1.2) * 0.17, sin(angle) * 1.4)
	var target_velocity := (patrol - position).limit_length(1.7)
	var away := position - diver_eye
	# Fish flee on the horizontal plane and regroup near their patch of reef.
	away.y = 0.0
	if detect_diver and away.length() < FLEE_DISTANCE and position.distance_to(home) < 4.2:
		var escape := away.normalized() if away.length_squared() > 0.0001 else Vector3.RIGHT
		target_velocity = escape * 3.0
	_velocity = _velocity.move_toward(target_velocity, 8.0 * dt)
	position += _velocity * dt
	position.y = clampf(position.y, minf(seabed_y + 0.45, -0.60), -0.60)
	if Vector2(_velocity.x, _velocity.z).length_squared() > 0.02:
		# The painted mesh faces local -X.
		rotation.y = lerp_angle(rotation.y, atan2(-_velocity.z, _velocity.x) + PI, minf(10.0 * dt, 1.0))
