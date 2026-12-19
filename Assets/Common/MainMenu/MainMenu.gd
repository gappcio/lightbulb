extends Control
class_name MainMenu

@export var _3D_Scene: Node3D
const BASE_WINDOW_SIZE: Vector2i = Vector2i(1920, 1080)


func _ready() -> void:
	AUDIO.play_music("Menu")
	get_window().size = BASE_WINDOW_SIZE * 0.5
	get_window().move_to_center()


func _on_button_start_new_game_pressed() -> void:
	GLOBAL.game.start_new_game()
	_3D_Scene.queue_free()
