extends GenericStateMachine


@export var character: Node


func _setup() -> void:
	if character == null:
		printerr("%s: character is not defined!" % name)
	for state: PlayerState in states_list:
		state.character = character


func notify_hit(amount: int) -> void:
	current_state.handle_event(&"hit", amount)


func notify_healed(amount: int) -> void:
	current_state.handle_event(&"healed", amount)


func notify_hp_changed(current_hp: int, max_hp: int) -> void:
	current_state.handle_event(&"hp_changed", current_hp, max_hp)


func notify_mana_changed(current_mana: float, max_mana: float) -> void:
	current_state.handle_event(&"mana_changed", current_mana, max_mana)


func notify_stamina_changed(current_stamina: float, max_stamina: float) -> void:
	current_state.handle_event(&"stamina_changed", current_stamina, max_stamina)
