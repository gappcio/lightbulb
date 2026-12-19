extends Control
class_name UI


@onready var damage_screen: ColorRect = $DamageScreen
@onready var player_health: ProgressBar = $PlayerHealth
@onready var message_label: Label = $Message
@onready var sprite: Sprite2D = $Zarowa


var message = [
	{"message": "How many tries you need to replace\n a lightbulb in a basement?", "weight": 1.0, "acc_weight": 0.0},
	{"message": "You've got this!", "weight": 1.0, "acc_weight": 0.0},
	{"message": "I believe in you!", "weight": 1.0, "acc_weight": 0.0},
	{"message": "You can't make an omelette\n without breaking some lightbulbs!", "weight": 1.0, "acc_weight": 0.0},
	{"message": "Maybe you should take a break?", "weight": 1.0, "acc_weight": 0.0},
	{"message": "Nothing is impossible!", "weight": 1.0, "acc_weight": 0.0},
	{"message": "lmao", "weight": 0.5, "acc_weight": 0.0},
]

var total_weight := 0.0
var acc_weight = []
var previous_message = null
var message_tween: Tween
var sprite_tween: Tween

func _ready() -> void:
	message_label.text = ""
	for mes in message:
		total_weight += mes["weight"]
		mes["acc_weight"] = total_weight
	#lol()


func pick_random_message() -> String:
	
	if previous_message == message[0]["message"]:
		previous_message = "Certainly more that this..."
		return "Certainly more that this..."
	
	var roll: float = randf_range(0.0, total_weight)
	for mes in message:
		if mes["acc_weight"] > roll:
			previous_message = mes["message"]
			return mes["message"] as String
	return "what"


func lol() -> void:
	for i in range(100):
		await get_tree().create_timer(1.0).timeout
		print(pick_random_message())


func _process(_delta: float) -> void:
	visible = GLOBAL.game.is_in_game


func show_damage_overlay() -> void:
	var tween = create_tween()
	tween.tween_property(damage_screen, "color", Color("ff00004a"), 0.01)
	tween.tween_property(damage_screen, "color", Color("ff000000"), 1.0)


func show_message() -> void:
	
	if message_tween and message_tween.is_running():
		message_tween.kill()
	
	var callback = func():
		message_label.text = ""
		
	message_tween = create_tween()
	var mes = pick_random_message()
	message_label.text = mes
	message_tween.tween_property(message_label, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.1)
	message_tween.tween_property(message_label, "modulate", Color(1.0, 1.0, 1.0, 1.0), 4.0)
	message_tween.tween_property(message_label, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)
	message_tween.tween_callback(callback)
	
	


func set_health(health: float) -> void:
	player_health.value = health
