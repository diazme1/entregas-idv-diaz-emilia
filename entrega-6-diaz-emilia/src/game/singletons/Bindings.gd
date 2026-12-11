extends Node

const FILE := "user://controles-entrega6.cfg"
const ACTIONS := {
	&"move_left": "Mover a la izquierda",
	&"move_right": "Mover a la derecha",
	&"jump": "Saltar",
	&"dash": "Impulso",
	&"attack_weapon1": "Ataque principal",
	&"attack_weapon2": "Ataque secundario",
	&"attack_weapon3": "Ataque especial",
	&"weapon_prev": "Arma anterior",
	&"weapon_next": "Arma siguiente",
	&"pause_menu": "Pausa",
}

const MOUSE_NAMES := {
	MOUSE_BUTTON_LEFT: "Clic izq.",
	MOUSE_BUTTON_RIGHT: "Clic der.",
	MOUSE_BUTTON_MIDDLE: "Clic central",
	MOUSE_BUTTON_WHEEL_UP: "Rueda arriba",
	MOUSE_BUTTON_WHEEL_DOWN: "Rueda abajo",
}

const KEY_NAMES := {
	KEY_LEFT: "Izquierda",
	KEY_RIGHT: "Derecha",
	KEY_UP: "Arriba",
	KEY_DOWN: "Abajo",
	KEY_SPACE: "Espacio",
}

var defaults: Dictionary = {}
var settings := ConfigFile.new()


func _ready() -> void:
	settings.load(FILE)
	for action: StringName in ACTIONS:
		defaults[action] = InputMap.action_get_events(action).duplicate()
		var stored: Variant = settings.get_value("controles", action, [])
		if stored is Array and not stored.is_empty():
			_set_events(action, stored)


func describe(action: StringName) -> String:
	var names := PackedStringArray()
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventKey:
			var key: Key = event.physical_keycode if event.physical_keycode != 0 else event.keycode
			names.append(KEY_NAMES.get(key, OS.get_keycode_string(key)))
		elif event is InputEventMouseButton:
			names.append(MOUSE_NAMES.get(event.button_index, "Botón %d" % event.button_index))
	return " / ".join(names)


func rebind(action: StringName, pressed: InputEvent) -> String:
	var binding: InputEvent
	if pressed is InputEventKey:
		var key := InputEventKey.new()
		key.physical_keycode = pressed.physical_keycode if pressed.physical_keycode != 0 else pressed.keycode
		binding = key
	elif pressed is InputEventMouseButton:
		if action == &"pause_menu":
			return "Elegí una tecla para la pausa."
		var mouse := InputEventMouseButton.new()
		mouse.button_index = pressed.button_index
		binding = mouse
	else:
		return "Elegí una tecla o botón del ratón."

	for other: StringName in ACTIONS:
		if other != action and InputMap.action_get_events(other).any(func(event: InputEvent) -> bool: return _matches(event, binding)):
			return "Ese control ya está en uso."

	var events: Array[InputEvent] = [binding]
	for previous: InputEvent in InputMap.action_get_events(action):
		if previous is InputEventMouseButton and binding is InputEventKey:
			events.append(previous)
		elif previous is InputEventKey and binding is InputEventMouseButton:
			events.append(previous)

	_set_events(action, events)
	settings.set_value("controles", action, events)
	settings.save(FILE)
	return ""


func reset() -> void:
	for action: StringName in ACTIONS:
		_set_events(action, defaults[action])
	if settings.has_section("controles"):
		settings.erase_section("controles")
		settings.save(FILE)


func _matches(a: InputEvent, b: InputEvent) -> bool:
	if a is InputEventKey and b is InputEventKey:
		var code_a: Key = a.physical_keycode if a.physical_keycode != 0 else a.keycode
		return b.physical_keycode == code_a
	return a.is_match(b)


func _set_events(action: StringName, events: Array) -> void:
	InputMap.action_erase_events(action)
	for event: InputEvent in events:
		InputMap.action_add_event(action, event)
