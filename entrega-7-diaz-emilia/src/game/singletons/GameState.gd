extends Node


signal weapon_tutorial(weapon: String, attacks: PackedStringArray)

var weapons_stash: Array = []
var weapons_available: Array = []


func notify_weapon_picked(weapon_scene: PackedScene) -> void:
	if !weapons_available.has(weapon_scene):
		weapons_available.push_back(weapon_scene)


signal current_player_changed(player)

var current_player: Player

func set_current_player(player: Player) -> void:
	current_player = player
	current_player_changed.emit(player)


signal level_won()

func notify_level_won() -> void:
	weapons_stash.append_array(weapons_available)
	weapons_available = []
	level_won.emit()
