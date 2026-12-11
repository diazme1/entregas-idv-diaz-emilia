extends Control

const SHEET := preload("res://assets/textures/player/player_sheet.png")
const RUINS := preload("res://assets/textures/tileset/ruins/Dungeon Ruins Tileset Day.png")
const RIDGE := Rect2(288, 173, 127, 35)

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
	var upper := Color("#22192d")
	var lower := Color("#b36d62")
	for band in 24:
		var y := floorf(float(band) * horizon / 24.0)
		draw_rect(Rect2(0, y, size.x, ceilf(horizon / 24.0)), upper.lerp(lower, float(band) / 23.0))

	var sun := Vector2(monument.x, horizon - 132)
	draw_circle(sun, 54, Color("#d78e70"))
	draw_circle(sun, 48, Color("#f6c68e"))
	draw_rect(Rect2(0, sun.y + 12, size.x, 3), Color(0.8, 0.48, 0.48, 0.28))
	draw_rect(Rect2(0, sun.y + 24, size.x, 4), Color(0.7, 0.40, 0.46, 0.32))

	for column in range(-1, int(size.x / 176.0) + 2):
		var x := column * 176.0 - fposmod(age * 3.0, 176.0)
		draw_texture_rect_region(RUINS, Rect2(x, horizon - 100, 176, 49), RIDGE, Color("#b7888f"))
		draw_texture_rect_region(RUINS, Rect2(column * 176.0 + 35, horizon - 79, 176, 49), RIDGE, Color("#76617e"))

	draw_colored_polygon(PackedVector2Array([
		Vector2(0, horizon - 61), Vector2(38, horizon - 72), Vector2(75, horizon - 53),
		Vector2(108, horizon - 46), Vector2(152, horizon - 53), Vector2(225, horizon - 44),
		Vector2(306, horizon - 49), Vector2(size.x, horizon - 58), size, Vector2(0, size.y)
	]), Color("#422d45"))
	draw_rect(Rect2(0, horizon + 7, size.x, size.y - horizon), Color("#281f33"))
	for step in 3:
		var width := 106.0 - 18.0 * step
		var y := monument.y - step * 6.0
		draw_rect(Rect2(monument.x - width / 2, y, width, 6), Color("#66475b"))
		draw_rect(Rect2(monument.x - width / 2, y, width, 2), Color("#d29479"))
	draw_rect(Rect2(monument.x + 42, monument.y - 86, 14, 86), Color("#3a293f"))
	draw_rect(Rect2(monument.x + 40, monument.y - 88, 18, 4), Color("#c58d76"))

	var idle_cell := floori(age / 0.15) % 6
	draw_texture_rect_region(SHEET, Rect2(monument.x - 50, monument.y - 96, 100, 100),
		Rect2(idle_cell * 32, 0, 32, 32))

	for index in 13:
		var x := fposmod(index * 51.0 + age * (5.0 + index % 3), size.x)
		var y := horizon - 19.0 - fposmod(index * 17.0 + age * 9.0, 103.0)
		draw_rect(Rect2(floorf(x), floorf(y), 2, 2), Color(0.99, 0.72, 0.46, 0.52))
