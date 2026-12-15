extends Node3D

@export var body: AnimatableBody3D

# Called when the node enters the scene tree for the first time.
func _process(delta: float) -> void:
	body.rotate(Vector3(0,1,0), 0.01)
