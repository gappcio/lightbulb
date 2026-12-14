extends MeshInstance3D

@export var _mesh: Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_mesh.visible = true
