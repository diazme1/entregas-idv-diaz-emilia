extends Node2D

const STONE := Color("#927052")
const RECESS := Color("#615044")
const RIM := Color("#c99a6a")
const SHADE := Color("#775641")

@export var area := Rect2(-272, 262, 552, 235)


func _draw() -> void:
	paint(self, area)


static func paint(canvas: CanvasItem, bounds: Rect2) -> void:
	var x := bounds.position.x
	var y := bounds.position.y
	var w := bounds.size.x
	var h := bounds.size.y
	var base := y + h
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(x, y + 28), Vector2(x + 31, y + 28), Vector2(x + 31, y),
		Vector2(x + w - 47, y), Vector2(x + w - 47, y + 19),
		Vector2(x + w - 19, y + 19), Vector2(x + w - 19, y + 83),
		Vector2(x + w, y + 83), Vector2(x + w, base - 20),
		Vector2(x + w - 22, base - 20), Vector2(x + w - 22, base),
		Vector2(x, base),
	]), STONE)
	var bay_width := w / 5.35
	for index in range(5):
		var left := x + index * bay_width + 10
		var bay_top := y + 24 + 14 * (index % 2)
		_bay(canvas, Rect2(left, bay_top, bay_width - 13, base - bay_top - 18), index)
	for line in [0.0, 7.0, h - 16.0, h - 10.0]:
		canvas.draw_rect(Rect2(x + 32, y + line, w - 81, 2), RIM)
	canvas.draw_rect(Rect2(x + 12, base - 8, w - 45, 3), SHADE)


static func _bay(canvas: CanvasItem, rect: Rect2, index: int) -> void:
	var left := rect.position.x
	var top := rect.position.y
	var right := rect.end.x
	var bottom := rect.end.y
	var middle := rect.get_center().x
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(left, bottom), Vector2(left, top + 30), Vector2(middle - 16, top + 10),
		Vector2(middle, top), Vector2(middle + 16, top + 10), Vector2(right, top + 30),
		Vector2(right, bottom),
	]), RECESS)
	canvas.draw_polyline(PackedVector2Array([
		Vector2(left, bottom), Vector2(left, top + 30), Vector2(middle - 16, top + 10),
		Vector2(middle, top), Vector2(middle + 16, top + 10), Vector2(right, top + 30),
		Vector2(right, bottom),
	]), RIM, 3.0)
	canvas.draw_rect(Rect2(left + 6, top + 34, 2, bottom - top - 44), SHADE)
	canvas.draw_rect(Rect2(right - 8, top + 34, 2, bottom - top - 44), SHADE)
	var slit := Vector2(middle - 5, top + 31)
	var glass := Color("#6fa296") if index % 2 == 0 else Color("#9eae86")
	canvas.draw_rect(Rect2(slit - Vector2(3, 3), Vector2(16, 49)), SHADE)
	canvas.draw_rect(Rect2(slit, Vector2(10, 43)), glass)
	canvas.draw_rect(Rect2(slit + Vector2(2, 0), Vector2(2, 43)), glass.lightened(0.23))
	canvas.draw_rect(Rect2(slit + Vector2(-4, 43), Vector2(18, 3)), RIM)
	var light := Vector2(right - 14, bottom - 31)
	canvas.draw_rect(Rect2(light - Vector2(4, 2), Vector2(8, 7)), SHADE)
	canvas.draw_rect(Rect2(light - Vector2(1, 6), Vector2(3, 7)), Color("#ebbc76"))
	for step in range(6):
		var block_x := left + 12 + fposmod(index * 13 + step * 19, rect.size.x - 23)
		var block_y := top + 87 + step * 9
		if block_y < bottom - 10:
			canvas.draw_rect(Rect2(block_x, block_y, 7, 2), SHADE)
