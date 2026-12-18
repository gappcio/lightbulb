extends Control
class_name MainMenu

@export var _Audio_manager: AudioManager
	
const BASE_WINDOW_SIZE: Vector2i = Vector2i(1920, 1080)


func _ready() -> void:
	_Audio_manager.play_sfx("Menu")
	get_window().size = BASE_WINDOW_SIZE * 0.5
	get_window().move_to_center()


func _on_button_start_new_game_pressed() -> void:
	GLOBAL.game.start_new_game()
