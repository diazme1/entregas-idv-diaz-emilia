extends Control

const Temple := preload("res://src/environment/TempleBackdrop.gd")
const SHEET := preload("res://assets/textures/player/player_sheet.png")

var age := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if is_visible_in_tree():
		age += delta
		queue_redraw()


func _draw() -> void:
	var horizon := floorf(size.y * 0.77)
	var monument := Vector2(floorf(size.x * 0.25), horizon)
	var upper := Color("#2d293a")
	var lower := Color("#a4745d")
	for band in 24:
		var y := floorf(float(band) * horizon / 24.0)
		draw_rect(Rect2(0, y, size.x, ceilf(horizon / 24.0)), upper.lerp(lower, float(band) / 23.0))



	Temple.paint(self, Rect2(-21, 13, size.x + 40, horizon - 7))
	draw_rect(Rect2(0, horizon + 8, size.x, size.y - horizon), Color("#302b37"))
	draw_rect(Rect2(0, horizon + 8, size.x, 3), Color("#b58361"))
	for step in 3:
		var width := 105.0 - 18.0 * step
		var y := monument.y - step * 6.0
		draw_rect(Rect2(monument.x - width / 2, y, width, 6), Color("#715448"))
		draw_rect(Rect2(monument.x - width / 2, y, width, 2), Color("#d3a077"))

	var idle_cell := floori(age / 0.15) % 6
	draw_texture_rect_region(SHEET, Rect2(monument.x - 50, monument.y - 96, 100, 100),
		Rect2(idle_cell * 32, 0, 32, 32))

	for index in 13:
		var x := fposmod(index * 51.0 + age * (5.0 + index % 3), size.x)
		var y := horizon - 19.0 - fposmod(index * 17.0 + age * 9.0, 103.0)
		draw_rect(Rect2(floorf(x), floorf(y), 2, 2), Color(0.99, 0.72, 0.46, 0.52))
