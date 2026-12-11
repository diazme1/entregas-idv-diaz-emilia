extends Node

@onready var player: Player = $Environment/Entities/Player
@onready var goal: Area2D = $Environment/Objects/Goal

var status: Label


func _ready() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	status = Label.new()
	status.position = Vector2(4, 3)
	status.add_theme_font_size_override(&"font_size", 7)
	status.add_theme_color_override(&"font_shadow_color", Color(0.05, 0.08, 0.11, 1))
	status.add_theme_constant_override(&"shadow_offset_y", 1)
	hud.add_child(status)
	status.text = "A/D  Mover   ·   Espacio  Saltar   ·   Ctrl  Impulso   ·   Clic  Disparar"
	player.died.connect(func() -> void: status.text = "Caíste  ·  R para volver a intentar")
	goal.reached.connect(func() -> void: status.text = "¡Portal alcanzado!  ·  R para reiniciar")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"reset") and not event.is_echo():
		get_tree().reload_current_scene()


func _physics_process(_delta: float) -> void:
	if player.global_position.y > 850 and not player.dead:
		player.notify_hit()
