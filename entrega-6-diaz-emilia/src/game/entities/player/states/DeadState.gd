extends PlayerState


func enter() -> void:
	character.died.emit()
	character._play_animation(&"die")


func exit() -> void:
	return


func update(delta: float) -> void:
	character._handle_deacceleration(delta)
	character._apply_movement(delta)


func handle_input(_event: InputEvent) -> void:
	return


func handle_event(_event: StringName, ..._values: Array) -> void:
	return

func _on_animation_finished(_anim_name: StringName) -> void:
	character._remove()
