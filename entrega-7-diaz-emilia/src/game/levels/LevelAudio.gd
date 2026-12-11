extends Node

const CALM := preload("res://assets/sound/bgm/Tracks/Ambience 1.ogg")
const ACTION := preload("res://assets/sound/bgm/Tracks/Action 1.ogg")
const WIND := preload("res://assets/sound/textures/desert-ambient.wav")

var calm: AudioStreamPlayer
var action: AudioStreamPlayer
var wind: AudioStreamPlayer
var danger_left := 0.0
var intensity := 0.0


func _ready() -> void:
	GameAudio.stop_game_over()
	calm = _start_loop(CALM, &"Música", -3.0)
	action = _start_loop(ACTION, &"Música", -65.0)
	wind = _start_loop(WIND, &"Ambiente", 0.0)
	GameAudio.combat_activity.connect(_on_combat)


func _process(delta: float) -> void:
	danger_left = maxf(0.0, danger_left - delta)
	var target := 1.0 if danger_left > 0.0 else 0.0
	intensity = move_toward(intensity, target, delta * (0.8 if target > intensity else 0.39))
	calm.volume_db = linear_to_db(maxf(0.0006, (1.0 - intensity) * 0.70))
	action.volume_db = linear_to_db(maxf(0.0006, intensity * 0.65))


func _on_combat() -> void:
	danger_left = 5.0


func _start_loop(source: AudioStream, bus: StringName, volume_db: float) -> AudioStreamPlayer:
	var track := AudioStreamPlayer.new()
	var stream := source.duplicate()
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	elif stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
	track.stream = stream
	track.bus = bus
	track.volume_db = volume_db
	track.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	track.tree_exiting.connect(track.stop)
	add_child(track)
	track.play()
	return track
