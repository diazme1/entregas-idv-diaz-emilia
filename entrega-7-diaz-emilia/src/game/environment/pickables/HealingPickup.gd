extends Area2D

@export_range(1, 10) var healing := 3

var collected := false
var time := 0.0


func _ready() -> void:
	body_entered.connect(_collect)


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _collect(body: Node2D) -> void:
	if collected or not body is Player or body.hp <= 0 or body.hp >= body.max_hp:
		return
	collected = true
	GameAudio.play_at(&"heal", body, -4.0)
	body.sum_hp(healing)
	queue_free()


func _draw() -> void:
	var center := Vector2(0, -8.0 + sin(time * 3.0) * 2.0)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-2, -7), center + Vector2(2, -7),
		center + Vector2(7, -2), center + Vector2(7, 2),
		center + Vector2(2, 7), center + Vector2(-2, 7),
		center + Vector2(-7, 2), center + Vector2(-7, -2),
	]), Color("#53312d"))
	draw_rect(Rect2(center - Vector2(5, 3), Vector2(10, 6)), Color("#d77656"))
	draw_rect(Rect2(center - Vector2(3, 5), Vector2(6, 10)), Color("#d77656"))
	draw_rect(Rect2(center - Vector2(3, 1), Vector2(6, 2)), Color("#fff0b4"))
	draw_rect(Rect2(center - Vector2(1, 3), Vector2(2, 6)), Color("#fff0b4"))
