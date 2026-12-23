class_name WreckBeacon
extends Area3D

## Trigger area inside the sunken ship cargo entrance to mark completion of the visual slice route.

signal entrance_reached

var triggered: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)


func reset_trigger() -> void:
	triggered = false


func _on_body_entered(body: Node3D) -> void:
	if triggered:
		return
	if body.is_in_group("diver"):
		triggered = true
		entrance_reached.emit()
