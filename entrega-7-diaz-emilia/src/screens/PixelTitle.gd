extends Control

const GLYPHS := {
	"A": [14, 17, 17, 31, 17, 17, 17],
	"B": [30, 17, 17, 30, 17, 17, 30],
	"D": [30, 17, 17, 17, 17, 17, 30],
	"E": [31, 16, 16, 30, 16, 16, 31],
	"I": [31, 4, 4, 4, 4, 4, 31],
	"L": [16, 16, 16, 16, 16, 16, 31],
	"M": [17, 27, 21, 21, 17, 17, 17],
	"N": [17, 25, 21, 19, 17, 17, 17],
	"R": [30, 17, 17, 30, 20, 18, 17],
	"S": [15, 16, 16, 14, 1, 1, 30],
	"U": [17, 17, 17, 17, 17, 17, 14],
}

var text := ""
var ink := Color("#ffd392")


func _ready() -> void:
	custom_minimum_size = Vector2(text.length() * 12, 19)


func _draw() -> void:
	var offset := 0
	for letter in text:
		if GLYPHS.has(letter):
			for y in 7:
				var row: int = GLYPHS[letter][y]
				for x in 5:
					if (row & (16 >> x)) != 0:
						draw_rect(Rect2(offset + x * 2 + 1, y * 2 + 3, 2, 2), Color("#7c514b"))
						draw_rect(Rect2(offset + x * 2, y * 2 + 1, 2, 2), ink)
		offset += 12
