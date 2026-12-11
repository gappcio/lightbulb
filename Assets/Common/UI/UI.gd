extends Control
class_name UI


@onready var damage_screen: ColorRect = $DamageScreen
@onready var player_health: ProgressBar = $PlayerHealth
@onready var Message: Label = $Message
@export var messages = [
"You've got this!" , 
"I believe in you!", 
"you can't make an omelette\n without breaking some lightbulbs!",
"Maybe you should take a break?",
"Nothing is impossible!",
"How many tries you need to replace\n an lightbulb in basement?"
]


func _process(_delta: float) -> void:
	visible = GLOBAL.game.is_in_game


func show_damage_overlay() -> void:
	var tween = create_tween()
	tween.tween_property(damage_screen, "color", Color("ff00004a"), 0.01)
	tween.tween_property(damage_screen, "color", Color("ff000000"), 1.0)

func show_message() -> void:
	var message_tween = create_tween()
	Message.text = messages.pick_random()
	message_tween.tween_property(Message, "visible", true, 4.0)
	message_tween.tween_property(Message, "visible", false, 1.0)

func set_health(health: float) -> void:
	player_health.value = health
