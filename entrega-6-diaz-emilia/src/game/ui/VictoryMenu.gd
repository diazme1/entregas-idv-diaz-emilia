extends Control


signal next_selected()
signal return_selected()


func _ready() -> void:
	hide()
	GameState.level_won.connect(_on_level_won)


func _on_level_won() -> void:
	get_tree().paused = true
	show()


func _on_next_button_pressed() -> void:
	next_selected.emit()


func _on_return_button_pressed() -> void:
	return_selected.emit()
