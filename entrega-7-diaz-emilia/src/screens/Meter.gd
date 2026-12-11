extends ProgressBar

var tone: Color


func _ready() -> void:
	value_changed.connect(_refresh)
	resized.connect(queue_redraw)


func _refresh(_value: float) -> void:
	queue_redraw()


func _draw() -> void:
	const CELLS := 6
	var width := floorf((size.x - (CELLS - 1) * 2.0) / CELLS)
	var filled := ratio * CELLS
	for index in CELLS:
		var x := index * (width + 2)
		draw_rect(Rect2(x, 0, width, 8), Color("#30252d"))
		draw_rect(Rect2(x + 1, 1, width - 2, 6), Color("#806251"))
		draw_rect(Rect2(x + 2, 2, width - 4, 4), Color("#504048"))
		var amount := floorf((width - 4) * clampf(filled - index, 0.0, 1.0))
		if amount > 0:
			draw_rect(Rect2(x + 2, 2, amount, 4), tone)
			draw_rect(Rect2(x + 2, 2, amount, 1), tone.lightened(0.42))
