extends Node
class_name AudioManager


@export var events: Array[AudioEvent] = []
@export_range(1, 64) var max_events: int = 64
@export var music: AudioStreamPlayer


var sound_library: Dictionary = {}
var sfx_players = 16
var sfx_available = []
var sfx_playing = []


func _ready() -> void:
	for event in events:
		if event != null:
			sound_library[event.id] = event
	
	for audio_player in range(sfx_players):
		var player = AudioStreamPlayer.new()
		add_child(player)
		
		player.finished.connect(_on_stream_finished.bind(player))
		
		player.bus = "SFX"
		player.name = "SFX" + str(audio_player)
		
		sfx_available.append(player)


func _on_stream_finished(player: AudioStreamPlayer) -> void:
	sfx_playing.erase(player)
	
	if not sfx_available.has(player):
		sfx_available.append(player)


func _process(_delta: float) -> void:
	for player: AudioStreamPlayer in get_children():
		if not player.playing and player.stream != null:
			player.stream = null


func play_sfx(id: StringName, volume_db: float = 0.0) -> void:
	if not sound_library.has(id):
		return
	
	var event: AudioEvent = sound_library[id]
	if event.stream == null:
		return
	
	var player: AudioStreamPlayer
	
	if not sfx_available.is_empty():
		player = sfx_available.pop_front()
	else:
		player = sfx_playing.pop_front()
		player.stop()
	
	player.stream = event.stream
	player.volume_db = volume_db
	player.bus = event.bus
	player.pitch_scale = randf_range(
		event.pitch_min,
		event.pitch_max
	)
	
	player.play()
	
	sfx_playing.append(player)


func play_music(id: StringName) -> void:
	
	if not sound_library.has(id):
		return
	
	var event: AudioEvent = sound_library[id]
	if event.stream == null:
		return
	
	music.stop()
	music.stream = event.stream
	music.play()


func stop_music() -> void:
	music.stop()
