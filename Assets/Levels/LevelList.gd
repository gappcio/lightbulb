class_name LevelList
extends Resource


@export var levels: Array[LevelData]


func get_level(id: int) -> LevelData:
	for level in levels:
		if level.level_id == id:
			return level
	return null
