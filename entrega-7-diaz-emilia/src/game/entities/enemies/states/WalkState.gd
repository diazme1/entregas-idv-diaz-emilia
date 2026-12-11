extends TurretState


@export var wander_radius: Vector2
@export var speed: float
@export var max_speed: float
@export var pathfinding_step_threshold: float = 5.0

var step_distance := 0.0
var path: PackedVector2Array = PackedVector2Array()


func enter() -> void:
	step_distance = 0.0
	if character.pathfinding != null:

		var random_point: Vector2 = (
			character.global_position +
			Vector2(
				randf_range(-wander_radius.x, wander_radius.x),
				randf_range(-wander_radius.y, wander_radius.y)
			)
		)

		path = character.pathfinding.get_simple_path(
			character.global_position,
			random_point
		)

		if path.is_empty() || path.size() == 1:
			finished.emit(&"idle")
		else:
			if character.target != null:
				character._play_animation(&"walk_alert")
			else:
				character._play_animation(&"walk")
	else:
		finished.emit(&"idle")


func exit() -> void:
	path = PackedVector2Array()


func update(_delta: float) -> void:
	if character._can_see_target():
		finished.emit(&"alert")
		return

	if path.is_empty():
		finished.emit(&"idle")
		return

	var next_point: Vector2 = path[0]

	while (
		character.global_position.distance_to(next_point) < pathfinding_step_threshold
	):
		path.remove_at(0)

		if path.is_empty():
			finished.emit(&"idle")
			return

		next_point = path[0]

	character.velocity = (
		character.velocity +
		character.global_position.direction_to(next_point) * speed
	).limit_length(max_speed)

	var previous := character.global_position
	character.move_and_slide()
	step_distance += previous.distance_to(character.global_position)
	if step_distance >= 42.0:
		step_distance = fmod(step_distance, 42.0)
		GameAudio.play_at(&"golem_move", character, -14.0)

	character.body_anim.flip_h =  character.velocity.x < 0


func _handle_body_entered(body: Node) -> void:
	super._handle_body_entered(body)

	character._play_animation(&"alert")


func _handle_body_exited(body) -> void:
	super._handle_body_exited(body)

	character._play_animation(&"go_normal")


func _on_animation_finished(anim_name: StringName) -> void:
	match anim_name:
		&"alert":
			character._play_animation(&"walk_alert")
		&"go_normal":
			character._play_animation(&"walk")


func handle_input(_event: InputEvent) -> void:
	return
