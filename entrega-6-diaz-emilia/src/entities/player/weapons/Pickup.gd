extends Area2D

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
	draw_circle(point, 11, Color(0.08, 0.14, 0.21, 0.85))
	draw_arc(point, 11, 0, TAU, 24, Color("#86e0c6"), 1, true)
	if weapon_id == 0:
		draw_texture_rect(STAFF, Rect2(point - Vector2(8, 8), Vector2(16, 16)), false)
	else:
		draw_line(point + Vector2(-5, 5), point + Vector2(6, -6), Color("#fff1c1"), 3)
		draw_line(point + Vector2(-6, 1), point + Vector2(-1, 6), Color("#86e0c6"), 2)
