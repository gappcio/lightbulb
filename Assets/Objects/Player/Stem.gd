extends RigidBody3D


func _integrate_forces(_state: PhysicsDirectBodyState3D) -> void:
	get_parent().state_stem = _state
