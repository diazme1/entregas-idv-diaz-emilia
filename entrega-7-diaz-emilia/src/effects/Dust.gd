extends Node2D

var duration := 0.30
var elapsed := 0.0
var velocities := PackedVector2Array()
var tint := Color("#c3edd7")


func burst(count: int, power: float, color: Color) -> void:
	tint = color
	for index in count:
		var angle := lerpf(-PI, 0.0, (index + randf()) / count)
		velocities.append(Vector2.from_angle(angle) * randf_range(20, power))
	z_index = 4
	queue_redraw()


func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= duration:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var opacity := 1.0 - elapsed / duration
	for index in velocities.size():
		var point := velocities[index] * elapsed + Vector2.DOWN * 90.0 * elapsed * elapsed
		draw_circle(point, (2 + index % 2) * opacity, Color(tint, opacity))
