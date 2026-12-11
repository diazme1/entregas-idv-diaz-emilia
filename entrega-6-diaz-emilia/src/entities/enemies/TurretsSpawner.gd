@tool

extends Node2D

@export var turret_scene: PackedScene
@export var amount: int
@export var spawn_on_ready := true

var spawned := false
@export var extents: Vector2: set = _set_extents
@export var pathfinding: PathfindAstar


func _ready() -> void:
	if Engine.is_editor_hint():
		queue_redraw()
	elif spawn_on_ready:
		spawn.call_deferred()


func spawn() -> void:
	if spawned:
		return
	spawned = true
	for i in amount:
		var turret_instance: Node = turret_scene.instantiate()
		var turret_pos: Vector2 = Vector2(
			randf_range(global_position.x, global_position.x + extents.x),
			randf_range(global_position.y, global_position.y + extents.y)
		)
		turret_instance.pathfinding = pathfinding
		add_child(turret_instance)
		turret_instance.initialize(turret_pos, self)


func _set_extents(value: Vector2) -> void:
	extents = value

	if Engine.is_editor_hint():
		queue_redraw()


func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(Rect2(Vector2.ZERO, extents), Color.BLUE, false)
