extends PlayerState


func enter() -> void:
	character._play_animation(&"idle")


func exit() -> void:
	return


func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"dash") and character.can_dash:
		finished.emit(&"dash")
	elif event.is_action_pressed(&"jump") and not event.is_echo():
		character.queue_jump()
		if character.has_ground_jump():
			finished.emit(&"jump")


func update(delta: float) -> void:

	character._handle_move_input(delta)
	if character.h_movement_direction != 0:
		finished.emit(&"walk")
	else:
		character._handle_deacceleration(delta)
		character._apply_movement(delta)
		if not character.grounded() or character.jump_buffer > 0.0:
			finished.emit(&"jump")
			return

		if character.is_on_floor_raycasted():
			character._play_animation(&"idle")
		else:
			if character.velocity.y > 0:
				character._play_animation(&"fall")
			else:
				character._play_animation(&"jump")


func _on_animation_finished(anim_name: StringName) -> void:
	return


func handle_event(event: StringName, value = null) -> void:
	match event:
		&"hit":
			character._handle_hit(value)
			if character.dead:
				finished.emit(&"dead")
