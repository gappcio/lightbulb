extends Area3D


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		AUDIO.stop_music()
		body.light.light_energy = 1.0
		body.freeze = true
