class_name ExpeditionMarker
extends StaticBody3D

var marker_id: String
var prompt: String

func setup(id: String, message: String, size: Vector3) -> void:
	marker_id = id
	prompt = message
	collision_layer = 8
	collision_mask = 0
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collision.shape = box
	add_child(collision)
