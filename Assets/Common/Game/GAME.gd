extends Node3D
class_name GameClass


@onready var level_container: Node3D = $LEVEL_CONTAINER
var player_dead
var is_in_game: bool = false
@onready var main_menu: MainMenu = $MainMenu
@export var level_list: LevelList
var current_level: Level


func _ready() -> void:
	# Load main menu
	#level_start()
	pass


func _process(_delta: float) -> void:
	pass


func start_new_game() -> void:
	# load level
	level_start(0)


func level_start(id: int) -> void:
	var level_data: LevelData = level_list.get_level(id)
	if not level_data:
		return
	
	if current_level:
		current_level.queue_free()
		await current_level.tree_exited
		current_level = null
	
	var scene: PackedScene = await load_scene_threaded(level_data.scene_path)
	if not scene:
		return
	
	current_level = scene.instantiate() as Level
	level_container.add_child(current_level)
	
	main_menu.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	is_in_game = true
	
	await get_tree().create_timer(0.1).timeout
	
	AUDIO.play_music("Music")
	
	spawn_dead_player()


func load_scene_threaded(path: String) -> PackedScene:
	ResourceLoader.load_threaded_request(path)
	
	var resource_status := ResourceLoader.load_threaded_get_status(path)
	while resource_status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
		resource_status = ResourceLoader.load_threaded_get_status(path)
	
	if resource_status != ResourceLoader.THREAD_LOAD_LOADED:
		push_error("Could not open scene")
		return null
	
	return ResourceLoader.load_threaded_get(path) as PackedScene


func load_last_checkpoint() -> void:
	if current_level:
		current_level.load_last_checkpoint()


func spawn_dead_player() -> void:
	var player_dead_node = load("uid://cr4hlvaxgld5v")
	player_dead = player_dead_node.instantiate()
	if current_level:
		current_level.call_deferred("add_child", player_dead)
		await get_tree().create_timer(0.1).timeout
		player_dead.global_position = Vector3(0.0, -100000.0, 0.0)
		player_dead.preload_smashed_mesh()
		var tween = create_tween()
		var enviroment = current_level.Level_enviroment.environment
		tween.tween_property(enviroment, "adjustment_brightness" , 1.0 , 1.5)
		
	
func end_level( ) -> void:
		var tween = create_tween()
		var enviroment = current_level.Level_enviroment.environment
		tween.tween_property(enviroment, "adjustment_brightness" , 0 , 1.5)
		UIMANAGER.message
		

func respawn_player() -> void:
	pass
