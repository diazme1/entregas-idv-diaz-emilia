extends GenericStateMachine


@export var character: Node


func _setup() -> void:
	if character == null:
		printerr("%s: character is not defined!" % name)
	for state: PlayerState in states_list:
		state.character = character
	if character != null:
		if character.has_signal(&"hit") and not character.hit.is_connected(notify_hit):
			character.hit.connect(notify_hit)
		if character.has_signal(&"healed") and not character.healed.is_connected(notify_healed):
			character.healed.connect(notify_healed)


func notify_hit(amount: int) -> void:
	current_state.handle_event(&"hit", amount)


func notify_healed(amount: int) -> void:
	current_state.handle_event(&"healed", amount)
