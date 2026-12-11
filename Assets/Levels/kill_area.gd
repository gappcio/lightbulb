extends Area3D



func _on_body_entered(body: RigidBody3D) -> void:
	print("entered")
	body.die()
