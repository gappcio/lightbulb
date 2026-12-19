extends RigidBody3D
class_name Player


@export_group("Health")
@export var health: float = 100.0
@export var max_health: float = 100.0

@export_group("Physics")
@export var push_force: float = 25.0
@export var roll_torque: float = 5.0
@export var tip_torque: float = 4.0 * 9.8 * 0.798 * 1.5
@export var max_roll_speed: float = 8.0
@export var jump_strength: float = 30.0
@export_range(0.1, 1.0, 0.01) var air_control: float = 0.75

@export_group("Damage")
@export var collision_damage_threshold: float = 20.0
@export var damage_multiplier_threshold: float = 30.0


## 0.0: wall, 0.5: 45 degree slope, 1.0: flat
@export var jumping_angle_threshold: float = 0.4

@onready var light: OmniLight3D = $OmniLight3D

var key_left
var key_right
var key_up
var key_down
var key_jump
var state: PhysicsDirectBodyState3D
var max_speed: float = 6.0
var acceleration: float = 5.0
var mouse_sensitivity := 0.15
var condition: BULB_CONDITION
var dead: bool = false


var fall_vector: Vector3 = Vector3.ZERO
var collision_damage_cooldown: float = 0.5

var collision_damage_timer: float = 0.0

var death_timer: float = 2.0
var death_timer_max: float = 2.0

var jump_buffer: float = 0.0
var jump_buffer_max: float = 0.3

var new_position: Variant = null

enum BULB_CONDITION {
	normal,
	cracked,
	almost_broken,
	broken, # dead state
}


@onready var phantom_camera_3d: PhantomCamera3D = $PhantomCamera3D
@onready var marker_mass_center: Marker3D = $MarkerMassCenter
@onready var marker_bulb_center: Marker3D = $MarkerBulbCenter


func _ready() -> void:
	pass


func _process(_delta: float) -> void:
	
	if health <= 0.0 and not dead:
		die()
	
	health = clamp(health, 0.0, max_health)
	
	if health > max_health * 0.66:
		condition = BULB_CONDITION.normal
	elif health > max_health * 0.33:
		condition = BULB_CONDITION.cracked
	elif health > 0.0:
		condition = BULB_CONDITION.almost_broken
	else:
		condition = BULB_CONDITION.broken


func _unhandled_input(event) -> void:
  # Trigger whenever the mouse moves.
	if event is InputEventMouseMotion:
		var pcam_rotation_degrees: Vector3
	# Assigns the current 3D rotation of the SpringArm3D node - to start off where it is in the editor.
		pcam_rotation_degrees = phantom_camera_3d.get_third_person_rotation_degrees()

	# Change the X rotation.
		pcam_rotation_degrees.x -= event.relative.y * mouse_sensitivity
		
	# Clamp the rotation in the X axis so it can go over or under the target.
		pcam_rotation_degrees.x = clampf(pcam_rotation_degrees.x, -80.0, 80.0)

	# Change the Y rotation value.
		pcam_rotation_degrees.y -= event.relative.x * mouse_sensitivity
		
	# Sets the rotation to fully loop around its target, but without going below or exceeding 0 and 360 degrees respectively.
		pcam_rotation_degrees.y = wrapf(pcam_rotation_degrees.y, 0.0, 360.0)
		
	# Change the SpringArm3D node's rotation and rotate around its target.
		phantom_camera_3d.set_third_person_rotation_degrees(pcam_rotation_degrees)


func _physics_process(delta: float) -> void:

	var input := Vector3.ZERO
	input.x = Input.get_axis("left", "right")
	input.z = Input.get_axis("forward", "backward")
	input = input.limit_length(1.0)

	if input == Vector3.ZERO:
		center_of_mass.x = lerp(center_of_mass.x, marker_mass_center.position.x, 0.2)
		center_of_mass.y = lerp(center_of_mass.y, marker_mass_center.position.y, 0.2)
		center_of_mass.z = lerp(center_of_mass.z, marker_mass_center.position.z, 0.2)
	else:
		center_of_mass.x = lerp(center_of_mass.x, marker_bulb_center.position.x, 0.2)
		center_of_mass.y = lerp(center_of_mass.y, marker_bulb_center.position.y, 0.2)
		center_of_mass.z = lerp(center_of_mass.z, marker_bulb_center.position.z, 0.2)
	
	if not dead:
		apply_rolling(input)
	
	if Input.is_action_just_pressed("jump"):
		
		
		jump_buffer = jump_buffer_max
	else:
		if jump_buffer <= 0.0:
			jump_buffer = 0.0
		else:
			jump_buffer -= delta
	
	if jump_buffer > 0.0 and is_on_floor():
		var jump_sounds = ["jump1","jump2","jump3","jump4"]
		AUDIO.play_sfx(jump_sounds.pick_random())
		apply_impulse(Vector3.UP * jump_strength)
		jump_buffer = 0.0


func get_move_direction(input: Vector3) -> Vector3:
	var forward: Vector3 = -phantom_camera_3d.global_basis.z
	var right: Vector3 = phantom_camera_3d.global_basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()
	return (right * input.x + forward * -input.z).limit_length(1.0)


func _integrate_forces(_state: PhysicsDirectBodyState3D) -> void:
	
	if new_position != null and state:
		state.transform.origin = new_position
		linear_velocity = Vector3.ZERO
		new_position = null
	
	state = _state
	
	_state.angular_velocity = _state.angular_velocity.limit_length(max_roll_speed)
	
	
	if collision_damage_timer > 0.0:
		collision_damage_timer -= _state.step
	
	var impact: float = 0.0
	
	for i in range(_state.get_contact_count()):
		
		var collider = _state.get_contact_collider_object(i)
		
		if not collider is Wall:
			continue
		
		var impulse := _state.get_contact_impulse(i)
		var impact_strength := Vector3(impulse.x * 2.0, impulse.y * 0.75, impulse.z * 2.0).length()
		impact = maxf(impact, impact_strength)
	
	if impact > collision_damage_threshold and collision_damage_timer <= 0.0:
		var damage := (impact - collision_damage_threshold)
		var damage_multiplier := 3.0
		if damage > damage_multiplier_threshold:
			damage_multiplier = 6.0
		take_damage(damage * damage_multiplier)
		collision_damage_timer = collision_damage_cooldown
	if impact < collision_damage_threshold and collision_damage_timer <= 0.0:
		#var landing_sounds = ["landing1","landing2","landing3"]
		pass


func load_checkpoint_position(checkpoint_position: Vector3) -> void:
	new_position = checkpoint_position


func is_on_floor() -> bool:
	if not state:
		return false
	for i in state.get_contact_count():
		if state.get_contact_local_normal(i).dot(Vector3.UP) > jumping_angle_threshold:
			return true
	return false


func die() -> void:
	var death_sounds = ["break1","break2"]
	AUDIO.play_sfx(death_sounds.pick_random())
	UIMANAGER.show_message()
	dead = true
	#Engine.time_scale = 0.2
	# spawn dead player
	
	var player_dead = GLOBAL.game.player_dead
	player_dead.explode(global_transform)
	
	# move player to checkpoint
	
	var active_checkpoint: Checkpoint
	for node in GLOBAL.game.current_level.checkpoint_list:
		if node.active:
			active_checkpoint = node
	
	visible = false
	freeze = true
	await get_tree().create_timer(5.0).timeout
	AUDIO.play_sfx("respawn")
	freeze = false
	visible = true
	global_position = active_checkpoint.global_position
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	
	
	health = max_health 
	UIMANAGER.set_health(health)
	dead = false


func take_damage(damage: float) -> void:
	var Damage_sounds = ["crack1","crack2"]
	AUDIO.play_sfx(Damage_sounds.pick_random())
	health -= damage
	UIMANAGER.show_damage_overlay()
	UIMANAGER.set_health(health)


func apply_rolling(input: Vector3) -> void:
	if input == Vector3.ZERO:
		return
	
	var in_air: float = float(not is_on_floor())
	var _air_control: float = air_control if in_air else 1.0
	
	var move_dir := get_move_direction(input)
	if move_dir == Vector3.ZERO:
		return
	
	var long_axis := global_basis.y.normalized()
	var torque := Vector3.UP.cross(move_dir)
	
	var roll_part := long_axis * torque.dot(long_axis)
	var tip_part := torque - roll_part
	
	apply_torque(roll_part * roll_torque + tip_part * tip_torque * _air_control)
	apply_central_force(move_dir * push_force * _air_control)
