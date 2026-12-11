extends Node
class_name GameLevel


signal return_requested()
signal restart_requested()
signal next_level_requested()


func _ready() -> void:
	randomize()


func _on_level_won() -> void:
	next_level_requested.emit()


func _on_return_requested() -> void:
	return_requested.emit()


func _on_restart_requested() -> void:
	restart_requested.emit()
