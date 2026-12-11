extends Camera2D

@onready var player: Player = get_parent()

@export var max_offset_h: float
@export var max_offset_y: float
@export var base_offset: Vector2
@export var offset_speed: float
@export var min_zoom: Vector2
@export var max_zoom: Vector2
@export var zoom_speed: float

var target_offset: Vector2


func _physics_process(delta: float) -> void:

	var velocity_factor: float = player.velocity.x / player.h_speed_limit

	target_offset = target_offset.lerp(
		base_offset + Vector2(
			velocity_factor * max_offset_h,
			abs(velocity_factor) * max_offset_y
		),
		offset_speed * delta
	)

	offset = offset.lerp(target_offset, offset_speed * delta)

	var max_zoom_target: Vector2 = abs(velocity_factor) * max_zoom

	var target_zoom: Vector2 = Vector2.ONE / Vector2(
		max(min_zoom.x, max_zoom_target.x),
		max(min_zoom.y, max_zoom_target.y)
	)

	zoom = lerp(zoom, target_zoom, zoom_speed * delta)
