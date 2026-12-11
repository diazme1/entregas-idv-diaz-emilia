extends Control

signal restart_selected
signal return_selected

const OPTIONS := preload("res://src/game/ui/OptionsMenu.tscn")

var options: Control


func _ready() -> void:
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"pause_menu") or event.is_echo() or is_instance_valid(options):
		return
	if not visible and get_tree().paused:
		return
	get_viewport().set_input_as_handled()
	if visible:
		_on_resume_button_pressed()
	else:
		get_tree().paused = true
		show()
		$Panel/VBoxContainer/ResumeButton.grab_focus()


func _on_resume_button_pressed() -> void:
	hide()
	get_tree().paused = false


func _on_options_button_pressed() -> void:
	if is_instance_valid(options):
		return
	$Panel.hide()
	options = OPTIONS.instantiate()
	add_child(options)
	options.closed.connect(_on_options_closed)


func _on_options_closed() -> void:
	options = null
	$Panel.show()
	$Panel/VBoxContainer/OptionsButton.grab_focus()


func _on_restart_button_pressed() -> void:
	restart_selected.emit()


func _on_return_button_pressed() -> void:
	return_selected.emit()
