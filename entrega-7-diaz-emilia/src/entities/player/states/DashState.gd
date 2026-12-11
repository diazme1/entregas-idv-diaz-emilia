extends PlayerState

@export var dash_speed: float = 500.0
@export var dash_duration: float = 0.18
@export var vertical_dash_multiplier: float = 0.65

var current_dash_time: float = 0.0
var dash_direction: Vector2 = Vector2.ZERO


func enter() -> void:
	current_dash_time = dash_duration
	character.can_dash = false
	character.coyote = 0.0

	var input_dir := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	input_dir.y *= vertical_dash_multiplier

	if input_dir != Vector2.ZERO:
		dash_direction = input_dir.normalized()
	else:
		dash_direction = Vector2.LEFT if character.body_pivot.scale.x < 0 else Vector2.RIGHT

	if dash_direction.x != 0.0:
		character.facing = signf(dash_direction.x)

	character.velocity = dash_direction * dash_speed
	character._play_animation(&"jump")


func exit() -> void:
	current_dash_time = 0.0
	if character.velocity.y < 0:
		character.velocity.y *= 0.2
	character.velocity.x = clamp(character.velocity.x, -character.h_speed_limit, character.h_speed_limit)


func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"jump") and not event.is_echo():
		character.queue_jump()


func update(delta: float) -> void:

	current_dash_time -= delta
	character.velocity = dash_direction * dash_speed
	character.move_and_slide()

	if current_dash_time <= 0.0:
		if character.is_on_floor_raycasted():
			character.can_dash = true
			if Input.is_action_pressed(&"move_left") or Input.is_action_pressed(&"move_right"):
				finished.emit(&"walk")
			else:
				finished.emit(&"idle")
		else:
			finished.emit(&"jump")


func _on_animation_finished(_anim_name: StringName) -> void:
	return


func handle_event(event: StringName, value = null) -> void:
	match event:
		&"hit":
			character._handle_hit(value)
			if character.dead:
				finished.emit(&"dead")
