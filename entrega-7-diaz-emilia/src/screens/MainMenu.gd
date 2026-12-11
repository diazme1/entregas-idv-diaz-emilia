extends Node

const OPTIONS := preload("res://src/game/ui/OptionsMenu.tscn")

@export var level_manager_scene: PackedScene
@export var mouse_cursor: Texture

@onready var buttons: VBoxContainer = $CanvasLayer/Container/Buttons

var options: Control


func _ready() -> void:
	GameAudio.stop_game_over()
	Input.set_custom_mouse_cursor(mouse_cursor)
	buttons.get_node("ExitButton").visible = not OS.has_feature("web")


func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_packed(level_manager_scene)


func _on_options_button_pressed() -> void:
	if is_instance_valid(options):
		return
	buttons.hide()
	options = OPTIONS.instantiate()
	$CanvasLayer/Container.add_child(options)
	options.closed.connect(_on_options_closed)


func _on_options_closed() -> void:
	options = null
	buttons.show()
	buttons.get_node("OptionsButton").grab_focus()


func _on_exit_button_pressed() -> void:
	get_tree().quit()
