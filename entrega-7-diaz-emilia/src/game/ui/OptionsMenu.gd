extends Control

signal closed

const FONT := preload("res://assets/fonts/Roboto-Bold.ttf")
const TITLE_FONT := preload("res://assets/fonts/DungeonFont.ttf")

var rows: Dictionary[StringName, Button] = {}
var selected: StringName
var status: Label
var back: Button
var reset: Button
var tab_button: Button
var controls: ScrollContainer
var audio: GridContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.10, 0.08, 0.08, 0.75)
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("#332925")
	frame.border_color = Color("#c2995b")
	frame.set_border_width_all(1)
	frame.content_margin_top = 3
	frame.content_margin_bottom = 3
	frame.content_margin_left = 8
	frame.content_margin_right = 8
	panel.add_theme_stylebox_override(&"panel", frame)
	panel.custom_minimum_size.x = 216
	center.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override(&"separation", 3)
	panel.add_child(layout)
	var title := _label("Opciones", 14)
	title.add_theme_font_override(&"font", TITLE_FONT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)
	status = _label("Elegí un control para cambiarlo.", 7)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(status)

	controls = ScrollContainer.new()
	controls.custom_minimum_size.y = 96
	controls.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	controls.follow_focus = true
	layout.add_child(controls)
	var list := GridContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override(&"v_separation", 2)
	list.columns = 2
	controls.add_child(list)
	for action: StringName in Bindings.ACTIONS:
		list.add_child(_label(Bindings.ACTIONS[action], 8))
		var key := _button(Bindings.describe(action))
		key.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		key.pressed.connect(_wait_for_binding.bind(action))
		rows[action] = key
		list.add_child(key)
	audio = _audio_controls()
	layout.add_child(audio)
	audio.hide()

	var footer := HBoxContainer.new()
	layout.add_child(footer)
	reset = _button("Restaurar")
	reset.pressed.connect(_restore_controls)
	footer.add_child(reset)
	tab_button = _button("Sonido")
	tab_button.pressed.connect(_toggle_audio)
	footer.add_child(tab_button)
	back = _button("Volver")
	back.pressed.connect(_close)
	footer.add_child(back)
	back.grab_focus()


func _audio_controls() -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override(&"h_separation", 8)
	grid.add_theme_constant_override(&"v_separation", 0)
	var box_off := _audio_icon(false, false)
	var box_on := _audio_icon(true, false)
	var knob := _audio_icon(true, true)
	for bus: StringName in GameAudio.BUSES:
		var index := AudioServer.get_bus_index(bus)
		grid.add_child(_label(bus, 8))

		var volume := HSlider.new()
		volume.min_value = -45.0
		volume.max_value = 0.0
		volume.step = 1.0
		volume.value = AudioServer.get_bus_volume_db(index)
		volume.custom_minimum_size.x = 65
		volume.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		volume.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		volume.add_theme_icon_override(&"grabber", knob)
		volume.add_theme_icon_override(&"grabber_highlight", knob)
		volume.tooltip_text = "Volumen de %s" % bus
		volume.value_changed.connect(func(db: float) -> void: GameAudio.set_level(bus, db))
		grid.add_child(volume)

		var mute := CheckBox.new()
		mute.text = "Silenciar"
		mute.add_theme_font_override(&"font", FONT)
		mute.add_theme_font_size_override(&"font_size", 8)
		mute.add_theme_icon_override(&"checked", box_on)
		mute.add_theme_icon_override(&"unchecked", box_off)
		mute.button_pressed = AudioServer.is_bus_mute(index)
		mute.toggled.connect(func(muted: bool) -> void: GameAudio.set_muted(bus, muted))
		grid.add_child(mute)
	return grid


func _audio_icon(selected: bool, slider: bool) -> ImageTexture:
	var icon := Image.create_empty(9, 9, false, Image.FORMAT_RGBA8)
	icon.fill(Color("#be9a67"))
	icon.fill_rect(Rect2i(1, 1, 7, 7), Color("#45342a"))
	if selected:
		icon.fill_rect(Rect2i(2, 2, 5, 5), Color("#e4c58f") if slider else Color("#9fd6bc"))
	return ImageTexture.create_from_image(icon)


func _toggle_audio() -> void:
	var showing_audio := not audio.visible
	audio.visible = showing_audio
	controls.visible = not showing_audio
	reset.visible = not showing_audio
	tab_button.text = "Controles" if showing_audio else "Sonido"
	_end_capture("Ajustá el volumen de cada grupo." if showing_audio else "Elegí un control para cambiarlo.")


func _label(text: String, size: int) -> Label:
	var result := Label.new()
	result.text = text
	result.add_theme_font_override(&"font", FONT)
	result.add_theme_font_size_override(&"font_size", size)
	return result


func _button(text: String) -> Button:
	var result := Button.new()
	result.text = text
	result.add_theme_font_override(&"font", FONT)
	result.add_theme_font_size_override(&"font_size", 8)
	return result


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		if event.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			if selected == &"":
				_close()
			else:
				_end_capture("Cambio cancelado.")
			return
	if selected == &"" or not event.is_pressed() or event.is_echo():
		return
	if not (event is InputEventKey or event is InputEventMouseButton):
		return
	get_viewport().set_input_as_handled()
	var error := Bindings.rebind(selected, event)
	if error.is_empty():
		_end_capture("Control actualizado.")
	else:
		status.text = error


func _wait_for_binding(action: StringName) -> void:
	_end_capture("Presioná una tecla o un botón. Esc cancela.")
	selected = action
	rows[action].text = "Esperando entrada"


func _end_capture(message: String) -> void:
	if selected != &"":
		rows[selected].text = Bindings.describe(selected)
	selected = &""
	status.text = message


func _restore_controls() -> void:
	Bindings.reset()
	_end_capture("Controles restaurados.")
	for action: StringName in rows:
		rows[action].text = Bindings.describe(action)


func _close() -> void:
	closed.emit()
	queue_free()
