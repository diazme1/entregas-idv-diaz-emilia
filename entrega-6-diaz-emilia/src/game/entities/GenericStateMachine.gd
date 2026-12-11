@abstract
class_name GenericStateMachine extends Node

signal state_changed(current_state: AbstractState)

@export var start_state: AbstractState

@export var states_list: Array[AbstractState]

var current_state: AbstractState = null
var active: bool = false : set = set_active

var _states_map: Dictionary[StringName, AbstractState] = {}


func _ready() -> void:
	set_active(false)
	setup.call_deferred()


func setup() -> void:
	if states_list.is_empty():
		return

	if start_state == null:
		start_state = states_list.front()

	_setup()
	initialize(start_state)


@abstract
func _setup() -> void


func initialize(initial_state: AbstractState) -> void:
	for state: AbstractState in states_list:
		_states_map[state.state_id] = state
		state.finished.connect(_change_state)

	set_active(true)

	_change_state(initial_state.state_id)


func set_active(is_active: bool) -> void:
	active = is_active
	set_physics_process(active)
	set_process_input(active)
	if not active:
		current_state = null


func _input(event: InputEvent) -> void:
	current_state.handle_input(event)


func _physics_process(delta: float) -> void:
	current_state.update(delta)


func _on_animation_finished(anim_name: StringName = &"") -> void:
	if !active:
		return
	current_state._on_animation_finished(anim_name)


func _change_state(state_name: StringName) -> void:
	if !active:
		return

	if current_state != null:
		current_state.exit()

	current_state = _states_map[state_name]

	state_changed.emit(current_state)

	current_state.enter()
