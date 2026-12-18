extends Node3D
class_name Level

@export var _AudioManager: AudioManager 

var checkpoint_list: Array[Checkpoint]


func _ready() -> void:
	# start a level
	_AudioManager.play_sfx("Music")
	# save checkpoints to a list
	var checkpoint_group_node := get_tree().get_first_node_in_group("checkpoints")
	for node in checkpoint_group_node.get_children():
		if node is Checkpoint:
			checkpoint_list.append(node)
	
	# spawn player in active checkpoint
	for checkpoint in checkpoint_list:
		if checkpoint.active:
			var player = GLOBAL.SCENE_PLAYER.instantiate()
			var player_container: Node3D
			player_container = get_tree().get_first_node_in_group("player_container")
			player_container.call_deferred("add_child", player)
			await player.tree_entered
			player.load_checkpoint_position(checkpoint.global_position)


func load_last_checkpoint() -> void:
	for checkpoint in checkpoint_list:
		if checkpoint.active:
			var player: Player = get_tree().get_first_node_in_group("player_container").get_child(0)
			player.load_checkpoint_position(checkpoint.global_position)
			return
