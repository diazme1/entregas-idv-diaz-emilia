extends Area2D

const SWORD := preload("res://assets/textures/player/hoja_umbral.png")
const STAFF := preload("res://assets/textures/player/staff.png")

var weapon_id := 0
var elapsed := 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var collision := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18
	collision.shape = circle
	add_child(collision)
	body_entered.connect(_picked)
	z_index = 4


func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()


func _picked(body: Node2D) -> void:
	if body is Player and not body.dead:
		body.weapon_manager.unlock(weapon_id)
		queue_free()


func _draw() -> void:
	var point := Vector2(0, sin(elapsed * 3.2) * 3)
	var rune := Color("#efba77") if weapon_id == 0 else Color("#83d6ca")
	var base := Vector2(0, 12)
	draw_rect(Rect2(base - Vector2(10, 0), Vector2(20, 5)), Color("#231a2b"))
	draw_rect(Rect2(base - Vector2(7, 2), Vector2(14, 2)), rune)
	draw_circle(point, 10, Color(0.11, 0.075, 0.14, 0.88))
	draw_arc(point, 11, 0, TAU, 24, rune, 1, true)
	var icon := STAFF if weapon_id == 0 else SWORD
	draw_texture_rect(icon, Rect2(point - Vector2(8, 8), Vector2(16, 16)), false)
