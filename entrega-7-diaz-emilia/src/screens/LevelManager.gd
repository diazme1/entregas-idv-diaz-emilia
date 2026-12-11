extends Node


@export var levels: Array[PackedScene]

@export_file_path("*.tscn") var main_menu_scene_path: String

@onready var current_level_container: Node = $CurrentLevelContainer

var level: int = 0

@export var mouse_cursor: Texture


func _ready() -> void:
	Input.set_custom_mouse_cursor(mouse_cursor, Input.CURSOR_ARROW, mouse_cursor.get_size() / 2)
	_setup_level.call_deferred(level)


func _setup_level(id: int) -> void:
	if id >= 0 && id < levels.size():

		get_tree().paused = false
		if current_level_container.get_child_count() > 0:
			for child in current_level_container.get_children():
				current_level_container.remove_child(child)
				child.queue_free()

		var level_instance: GameLevel = levels[id].instantiate()
		current_level_container.add_child(level_instance)
		level_instance.return_requested.connect(_return_called)
		level_instance.restart_requested.connect(_restart_called)
		level_instance.next_level_requested.connect(_next_called)


func _return_called() -> void:
	GameState.weapons_stash.clear()
	GameState.weapons_available.clear()
	GameState.current_player = null
	get_tree().paused = false
	get_tree().change_scene_to_file(main_menu_scene_path)


func _restart_called() -> void:
	GameState.weapons_available = []
	_setup_level.call_deferred(level)


func _next_called() -> void:
	level = min(level + 1, levels.size() - 1)
	_setup_level.call_deferred(level)
