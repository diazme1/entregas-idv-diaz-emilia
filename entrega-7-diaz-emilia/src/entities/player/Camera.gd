extends Camera2D

@onready var player: Player = get_parent()

@export var max_offset_h: float
@export var max_offset_y: float
@export var offset_speed: float
@export var min_zoom: Vector2
@export var max_zoom: Vector2
@export var zoom_speed: float

var target_offset: Vector2
var smooth_offset := Vector2.ZERO
var impact := 0.0


func kick(strength: float) -> void:
	impact = maxf(impact, strength)


func _physics_process(delta: float) -> void:

	var velocity_factor: float = clampf(player.velocity.x / player.h_speed_limit, -1.0, 1.0)

	target_offset = target_offset.lerp(
		Vector2(velocity_factor * max_offset_h,
		abs(velocity_factor) * max_offset_y + clampf(player.velocity.y / 420.0, 0, 1) * 24.0),
		offset_speed * delta
	)

	smooth_offset = smooth_offset.lerp(target_offset, offset_speed * delta)
	impact = maxf(0.0, impact - 4.8 * delta)
	var rattle := Vector2(randf_range(-3, 3), randf_range(-2, 4)) * impact * impact
	offset = smooth_offset + rattle + Vector2.DOWN * impact * 3.0

	var max_zoom_target: Vector2 = abs(velocity_factor) * max_zoom

	var target_zoom: Vector2 = Vector2.ONE / Vector2(
		max(min_zoom.x, max_zoom_target.x),
		max(min_zoom.y, max_zoom_target.y)
	)

	zoom = lerp(zoom, target_zoom, zoom_speed * delta)
