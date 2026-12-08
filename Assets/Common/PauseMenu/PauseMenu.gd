extends CanvasLayer
class_name PauseMenuClass


func _ready() -> void:
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel") and GLOBAL.game.is_in_game:
		if get_tree().paused:
			visible = false
			get_tree().paused = false
			UIMANAGER.visible = true
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			visible = true
			get_tree().paused = true
			UIMANAGER.visible = false
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_button_exit_game_pressed() -> void:
	get_tree().quit()


func _on_button_load_checkpoint_pressed() -> void:
	GLOBAL.game.load_last_checkpoint()
