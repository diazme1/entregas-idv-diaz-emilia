extends Node

const Temple := preload("res://src/environment/TempleBackdrop.gd")
const Pickup := preload("res://src/entities/player/weapons/Pickup.gd")

@onready var player: Player = $Environment/Entities/Player
@onready var goal: Area2D = $Environment/Objects/Goal
@onready var enemies: Node2D = $Environment/Entities/Enemies

func _ready() -> void:
	var hall := Temple.new()
	hall.z_index = -2
	$Environment.add_child(hall)
	var music := AudioStreamPlayer.new()
	var stream := preload("res://assets/audio/ruinas.wav").duplicate() as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
	music.stream = stream
	music.bus = &"Música"
	add_child(music)
	tree_exiting.connect(music.stop)
	music.play()


var pickups_placed := false
var first_wave := false
var second_wave := false


func _physics_process(_delta: float) -> void:
	if not pickups_placed:
		pickups_placed = true
		_place_pickup.call_deferred(0, 340.0)
		_place_pickup.call_deferred(1, -21.0)
	if player.dead:
		return
	if player.global_position.x > 450.0 and not first_wave:
		first_wave = true
		enemies.get_node("TurretsSpawner").spawn.call_deferred()
	if player.global_position.x > 1120.0 and not second_wave:
		second_wave = true
		enemies.get_node("TurretsSpawner2").spawn.call_deferred()
	if player.global_position.y > 850.0:
		player.notify_hit(player.max_hp)


func _place_pickup(weapon_id: int, x: float) -> void:
	var ray := PhysicsRayQueryParameters2D.create(Vector2(x, 405), Vector2(x, 550), 1)
	var floor_hit := player.get_world_2d().direct_space_state.intersect_ray(ray)
	var pickup := Pickup.new()
	pickup.weapon_id = weapon_id
	$Environment/Objects.add_child(pickup)
	var y: float = floor_hit.position.y - 15.0 if not floor_hit.is_empty() else 455.0
	pickup.global_position = Vector2(x, y)
