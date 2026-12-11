extends Control

var fraction := 1.0:
	set(value):
		fraction = clampf(value, 0.0, 1.0)
		queue_redraw()


func _draw() -> void:
	var shape := PackedVector2Array([
		Vector2(2, 5), Vector2(5, 2), Vector2(10, 2), Vector2(13, 5),
		Vector2(16, 2), Vector2(21, 2), Vector2(24, 5), Vector2(24, 11),
		Vector2(13, 23), Vector2(2, 11),
	])
	var red := Color("#8a4c5a").lerp(Color("#ed7770"), fraction)
	draw_colored_polygon(shape, red)
	shape.append(shape[0])
	draw_polyline(shape, Color("#2d2032"), 3)
	draw_polyline(PackedVector2Array([Vector2(6, 5), Vector2(9, 5), Vector2(11, 7)]), Color("#ffe0a4"), 2)
	draw_line(Vector2(5, 7), Vector2(5, 10), Color("#f8bd89"), 2)
	draw_line(Vector2(13, 19), Vector2(19, 13), red.darkened(0.30), 2)
