extends Node3D

@export var body: AnimatableBody3D

func _process(_delta: float) -> void:
	body.rotate(Vector3(0,1,0), 0.01)
