extends Node

signal combat_activity

const SETTINGS := "user://sonido-entrega7.cfg"
const BUSES: Array[StringName] = [&"Música", &"Ambiente", &"Efectos", &"Interfaz"]
const UI_CLICK := "res://assets/sound/UI/Minimalist1.ogg"
const UI_FOCUS := "res://assets/sound/UI/Minimalist4.ogg"
const GAME_OVER := "res://assets/sound/bgm/gameOver.ogg"
const CUES := {
	&"footstep": ["res://assets/sound/sfx/movement/16_human_walk_stone_1.wav", "res://assets/sound/sfx/movement/16_human_walk_stone_2.wav", "res://assets/sound/sfx/movement/16_human_walk_stone_3.wav"],
	&"jump": ["res://assets/sound/sfx/jump/12_human_jump_1.wav", "res://assets/sound/sfx/jump/12_human_jump_2.wav"],
	&"land": ["res://assets/sound/sfx/jump/13_human_jump_land_1.wav"],
	&"dash": ["res://assets/sound/sfx/movement/15_human_dash_1.wav"],
	&"hurt": ["res://assets/sound/sfx/player/11_human_damage_1.wav", "res://assets/sound/sfx/player/11_human_damage_2.wav"],
	&"death": ["res://assets/sound/sfx/player/14_human_death_spin.wav"],
	&"sword": ["res://assets/sound/sfx/attacks/sword/07_human_atk_sword_1.wav", "res://assets/sound/sfx/attacks/sword/07_human_atk_sword_2.wav"],
	&"sword_hit": ["res://assets/sound/sfx/attacks/sword/26_sword_hit_1.wav"],
	&"spell": ["res://assets/sound/sfx/attacks/staff/10_human_special_atk_1.wav"],
	&"wind": ["res://assets/sound/sfx/attacks/staff/shockwave.ogg"],
	&"explosion": ["res://assets/sound/sfx/attacks/staff/explosion.wav"],
	&"golem_alert": ["res://assets/sound/sfx/enemies/Hiss.wav"],
	&"golem_move": ["res://assets/sound/sfx/enemies/rocks.wav"],
	&"golem_attack": ["res://assets/sound/sfx/enemies/20_orc_special_atk.wav"],
	&"golem_hurt": ["res://assets/sound/sfx/enemies/21_orc_damage_1.wav"],
	&"golem_death": ["res://assets/sound/sfx/enemies/24_orc_death_spin.wav"],
	&"heal": ["res://assets/sound/sfx/extras/Bite.wav"],
	&"pickup": ["res://assets/sound/UI/Minimalist4.ogg"],
}

var preferences := ConfigFile.new()
var loaded_cues: Dictionary[StringName, Array] = {}
var interface_player: AudioStreamPlayer
var focus_player: AudioStreamPlayer
var game_over: AudioStreamPlayer
var focus_time := 0


func _ready() -> void:
	preferences.load(SETTINGS)
	for bus: StringName in BUSES:
		var index := AudioServer.get_bus_index(bus)
		if preferences.has_section_key("volumen", bus):
			AudioServer.set_bus_volume_db(index, preferences.get_value("volumen", bus))
		AudioServer.set_bus_mute(index, preferences.get_value("silencio", bus, false))

	for cue: StringName in CUES:
		var clips: Array[AudioStream] = []
		for path: String in CUES[cue]:
			clips.append(load(path) as AudioStream)
		loaded_cues[cue] = clips

	interface_player = _interface_player(load(UI_CLICK))
	interface_player.max_polyphony = 3
	focus_player = _interface_player(load(UI_FOCUS))
	focus_player.volume_db = -7.0
	get_tree().node_added.connect(_on_node_added)


func play_at(cue: StringName, actor: Node2D, volume_db := 0.0, while_paused := false) -> void:
	var variants: Array = loaded_cues[cue]
	var effect := AudioStreamPlayer2D.new()
	effect.stream = variants.pick_random()
	effect.bus = &"Efectos"
	if while_paused:
		effect.process_mode = Node.PROCESS_MODE_ALWAYS
	effect.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	effect.volume_db = volume_db
	effect.max_distance = 540.0
	effect.pitch_scale = randf_range(0.92, 1.09)
	effect.finished.connect(effect.queue_free)
	effect.tree_exiting.connect(effect.stop)
	actor.add_child(effect)
	effect.play()


func mark_combat() -> void:
	combat_activity.emit()


func play_game_over() -> void:
	stop_game_over()
	game_over = _interface_player(load(GAME_OVER))
	game_over.bus = &"Música"
	game_over.volume_db = -3.0
	game_over.finished.connect(game_over.queue_free)
	game_over.play()


func stop_game_over() -> void:
	if is_instance_valid(game_over):
		game_over.stop()
		game_over.queue_free()
	game_over = null


func set_level(bus: StringName, db: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), db)
	preferences.set_value("volumen", bus, db)
	preferences.save(SETTINGS)


func set_muted(bus: StringName, muted: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index(bus), muted)
	preferences.set_value("silencio", bus, muted)
	preferences.save(SETTINGS)


func _interface_player(stream: AudioStream) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = &"Interfaz"
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.tree_exiting.connect(player.stop)
	add_child(player)
	return player


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		node.pressed.connect(_play_click)
		node.focus_entered.connect(_play_focus)
		node.mouse_entered.connect(_play_focus)


func _play_click() -> void:
	interface_player.play()


func _play_focus() -> void:
	var now := Time.get_ticks_msec()
	if now - focus_time >= 90:
		focus_time = now
		focus_player.play()
