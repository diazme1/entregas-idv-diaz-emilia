extends TurretState

@export var idle_timer: Timer


func enter() -> void:
	character.velocity = Vector2.ZERO

	if character.target != null:
		character._play_animation(&"idle_alert")
	else:
		character._play_animation(&"idle")
	idle_timer.start()


func update(_delta: float) -> void:
	character.move_and_slide()

	if character._can_see_target():
		finished.emit(&"alert")


func exit() -> void:
	idle_timer.stop()


func _on_idle_timer_timeout() -> void:
	finished.emit(&"walk")


func _handle_body_entered(body: Node) -> void:
	super._handle_body_entered(body)

	character._play_animation(&"alert")


func _handle_body_exited(body: Node) -> void:
	super._handle_body_exited(body)

	character._play_animation(&"go_normal")


func _on_animation_finished(anim_name: StringName) -> void:
	match anim_name:
		&"alert":
			character._play_animation(&"idle_alert")
		&"go_normal":
			character._play_animation(&"idle")


func handle_input(_event: InputEvent) -> void:
	return
