@abstract
class_name AbstractState extends Node


@warning_ignore("unused_signal")
signal finished(next_state_name: StringName)


@export var state_id: StringName


@abstract
func enter() -> void


@abstract
func exit() -> void


@abstract
func handle_input(event: InputEvent) -> void


@abstract
func update(delta: float) -> void


@abstract
func _on_animation_finished(anim_name: StringName) -> void


@abstract
func handle_event(event: StringName, ...values: Array) -> void
