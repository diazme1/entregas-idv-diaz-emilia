extends Node

const LEVEL := preload("res://src/Main.tscn")
const SETTINGS_PATH := "user://opciones.cfg"
const EDITABLE_ACTIONS := {
	&"move_left": "Izquierda",
	&"move_right": "Derecha",
	&"jump": "Salto",
	&"dash": "Impulso",
	&"special_attack": "Ataque especial",
	&"weapon_next": "Arma siguiente",
	&"weapon_prev": "Arma anterior",
}
const INK := Color("#14192a")
const TEXT := Color("#f7f2df")
const ACCENT := Color("#b7e6d3")

var settings := ConfigFile.new()
var binding_button: Button
var binding_action: StringName
var level: Node
var hud: PanelContainer
var overlay: Control
var panel: PanelContainer
var menu: VBoxContainer
var health: Label
var health_bar: ProgressBar
var supplies: Label
var objective: Label
var screen := &"main"
var options_return := &"main"


func _ready() -> void:
	_load_settings()
	var interface := CanvasLayer.new()
	add_child(interface)

	hud = PanelContainer.new()
	hud.position = Vector2(12, 10)
	hud.add_theme_stylebox_override(&"panel", _style(INK))
	interface.add_child(hud)

	var readout := VBoxContainer.new()
	hud.add_child(readout)
	health = _label("", 13)
	supplies = _label("", 11)
	objective = _label("Buscá el portal  ·  Esc para pausar", 11)
	readout.add_child(health)
	health_bar = ProgressBar.new()
	health_bar.show_percentage = false
	health_bar.custom_minimum_size = Vector2(144, 5)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color("#569e8b")
	bar_fill.set_corner_radius_all(2)
	var bar_back := bar_fill.duplicate() as StyleBoxFlat
	bar_back.bg_color = Color("#263043")
	health_bar.add_theme_stylebox_override(&"fill", bar_fill)
	health_bar.add_theme_stylebox_override(&"background", bar_back)
	readout.add_child(health_bar)
	readout.add_child(supplies)
	readout.add_child(objective)

	overlay = Control.new()
	interface.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.04, 0.06, 0.12, 0.77)
	overlay.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel = PanelContainer.new()
	panel.custom_minimum_size.x = 286
	panel.add_theme_stylebox_override(&"panel", _style(INK))
	center.add_child(panel)
	_show_main()


func _label(content: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = content
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", TEXT)
	return label


func _style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("#47665f")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 13
	style.content_margin_right = 13
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style


func _dialog(title: String, description: String) -> void:
	if is_instance_valid(menu):
		panel.remove_child(menu)
		menu.queue_free()
	menu = VBoxContainer.new()
	menu.add_theme_constant_override(&"separation", 6)
	panel.add_child(menu)
	var heading := _label(title, 22)
	heading.add_theme_color_override(&"font_color", ACCENT)
	menu.add_child(heading)
	menu.add_child(_label(description, 12))
	overlay.show()


func _button(caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 26
	button.add_theme_font_size_override(&"font_size", 13)
	button.add_theme_stylebox_override(&"normal", _style(Color("#202d3e")))
	button.add_theme_stylebox_override(&"hover", _style(Color("#30504f")))
	button.pressed.connect(callback)
	menu.add_child(button)


func _show_main() -> void:
	get_tree().paused = false
	_remove_level()
	screen = &"main"
	hud.hide()
	_dialog("Ruinas del umbral", "Atravesá las ruinas y activá el portal.")
	_button("Jugar", _start)
	_button("Opciones", _show_options.bind(&"main"))
	if not OS.has_feature("web"):
		_button("Salir", get_tree().quit)


func _start() -> void:
	get_tree().paused = false
	_remove_level()
	level = LEVEL.instantiate()
	level.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(level)
	level.player.hp_changed.connect(_show_health)
	level.player.weapon_manager.changed.connect(_show_equipment)
	level.player.died.connect(_finish.bind(false), CONNECT_DEFERRED)
	level.goal.reached.connect(_finish.bind(true), CONNECT_DEFERRED)
	_show_health(level.player.hp, level.player.max_hp)
	_show_equipment("Buscá un arma", 12.0, 12.0)
	screen = &"playing"
	overlay.hide()
	hud.show()


func _remove_level() -> void:
	if is_instance_valid(level):
		remove_child(level)
		level.queue_free()
	level = null


func _show_health(current: int, maximum: int) -> void:
	health.text = "Salud  %d / %d" % [current, maximum]
	health_bar.max_value = maximum
	health_bar.value = current


func _show_equipment(weapon: String, mana: float, stamina: float) -> void:
	supplies.text = "%s   ·   Maná %d   ·   Energía %d" % [weapon, ceili(mana), ceili(stamina)]


func _pause() -> void:
	screen = &"pause"
	get_tree().paused = true
	_dialog("Pausa", "La partida está detenida.")
	_button("Continuar", _resume)
	_button("Opciones", _show_options.bind(&"pause"))
	_button("Reiniciar", _start)
	_button("Menú principal", _show_main)


func _resume() -> void:
	screen = &"playing"
	overlay.hide()
	get_tree().paused = false


func _finish(victory: bool) -> void:
	if screen != &"playing":
		return
	screen = &"result"
	get_tree().paused = true
	if victory:
		_dialog("¡Portal activado!", "Completaste el recorrido.")
	else:
		_dialog("Fin de la partida", "Volvé a intentarlo desde la entrada.")
	_button("Volver a jugar", _start)
	_button("Menú principal", _show_main)


func _show_options(from: StringName) -> void:
	options_return = from
	screen = &"options"
	_dialog("Opciones", "Clic izquierdo y derecho para atacar.")
	var keys := GridContainer.new()
	keys.columns = 2
	keys.add_theme_constant_override(&"h_separation", 12)
	keys.add_theme_constant_override(&"v_separation", 1)
	var key_style := StyleBoxFlat.new()
	key_style.bg_color = Color("#202d3e")
	key_style.set_corner_radius_all(3)
	key_style.content_margin_top = 1
	key_style.content_margin_bottom = 1
	menu.add_child(keys)
	for action: StringName in EDITABLE_ACTIONS:
		keys.add_child(_label(EDITABLE_ACTIONS[action], 12))
		var button := Button.new()
		button.custom_minimum_size = Vector2(124, 19)
		button.add_theme_stylebox_override(&"normal", key_style)
		button.add_theme_font_size_override(&"font_size", 11)
		button.text = _binding_name(action)
		button.pressed.connect(_listen_for_key.bind(action, button))
		keys.add_child(button)

	for bus: String in ["Música", "Efectos"]:
		keys.add_child(_label(bus, 12))
		var volume := HSlider.new()
		volume.min_value = 0.0
		volume.max_value = 1.0
		volume.step = 0.05
		volume.value = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(bus))
		volume.value_changed.connect(_set_volume.bind(bus))
		keys.add_child(volume)

	_button("Volver", _close_options)


func _binding_name(action: StringName) -> String:
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventKey:
			return OS.get_keycode_string(event.keycode)
	return "Sin tecla"


func _listen_for_key(action: StringName, button: Button) -> void:
	if is_instance_valid(binding_button):
		binding_button.text = _binding_name(binding_action)
	binding_action = action
	binding_button = button
	binding_button.text = "Presioná una tecla"


func _apply_binding(action: StringName, code: Key) -> void:
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventKey:
			InputMap.action_erase_event(action, event)
	var event := InputEventKey.new()
	event.keycode = code
	InputMap.action_add_event(action, event)


func _set_volume(value: float, bus: String) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(bus), value)
	settings.set_value("audio", bus, value)
	settings.save(SETTINGS_PATH)


func _load_settings() -> void:
	if settings.load(SETTINGS_PATH) != OK:
		return
	for action: StringName in EDITABLE_ACTIONS:
		if settings.has_section_key("keys", action):
			_apply_binding(action, settings.get_value("keys", action))
	for bus: String in ["Música", "Efectos"]:
		if settings.has_section_key("audio", bus):
			AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(bus), settings.get_value("audio", bus))


func _capture_binding(event: InputEvent) -> bool:
	if screen != &"options" or not is_instance_valid(binding_button):
		return false
	if not event is InputEventKey or not event.pressed or event.echo:
		return false
	if event.keycode not in [KEY_ESCAPE, KEY_SHIFT, KEY_ALT, KEY_META]:
		_apply_binding(binding_action, event.keycode)
		settings.set_value("keys", binding_action, event.keycode)
		settings.save(SETTINGS_PATH)
	binding_button.text = _binding_name(binding_action)
	binding_button = null
	return true


func _close_options() -> void:
	binding_button = null
	if options_return == &"pause":
		_pause()
	else:
		_show_main()


func _input(event: InputEvent) -> void:
	if _capture_binding(event):
		get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed(&"pause_menu") or event.is_echo():
		return
	match screen:
		&"playing":
			_pause()
		&"pause":
			_resume()
		&"options":
			_close_options()
	get_viewport().set_input_as_handled()
