extends PlayerState


func enter() -> void:
	if character.has_ground_jump() and character.jump_buffer > 0.0:
		character.launch_jump(false)
	character._play_animation(&"jump")


func exit() -> void:
	pass


func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"dash") and character.can_dash:
		finished.emit(&"dash")
	elif event.is_action_pressed(&"jump") and not event.is_echo():
		character.queue_jump()
		if character.has_ground_jump():
			character.launch_jump(false)
		elif character.air_jump_available and not character.near_landing():
			character.launch_jump(true)


func update(delta: float) -> void:
	character._handle_move_input(delta)
	if character.h_movement_direction == 0:
		character._handle_deacceleration(delta)
	character._apply_movement(delta)

	if not character.grounded():
		character._play_animation(&"fall" if character.velocity.y > 0 else &"jump")
		return
	if character.jump_buffer > 0.0:
		character.launch_jump(false)
		return
	finished.emit(&"idle" if character.h_movement_direction == 0 else &"walk")


func _on_animation_finished(_anim_name: StringName) -> void:
	pass


func handle_event(event: StringName, value = null) -> void:
	if event == &"hit":
		character._handle_hit(value)
		if character.dead:
			finished.emit(&"dead")
