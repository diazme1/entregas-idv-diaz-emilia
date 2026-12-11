class_name PathfindAstar extends TileMapLayer

@export_enum("Cardinal", "Cardinal y diagonal") var connection_type: int

var graph := AStar2D.new()
var point_ids: Dictionary[Vector2i, int] = {}


func _ready() -> void:
	for cell: Vector2i in get_used_cells_by_id(0):
		var id := point_ids.size()
		point_ids[cell] = id
		graph.add_point(id, map_to_local(cell))

	for cell: Vector2i in point_ids:
		for direction: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i(1, 1), Vector2i(-1, 1)]:
			var neighbor := cell + direction
			if not point_ids.has(neighbor):
				continue
			if direction.x != 0 and direction.y != 0:
				if connection_type == 0 or not point_ids.has(cell + Vector2i(direction.x, 0)) or not point_ids.has(cell + Vector2i(0, direction.y)):
					continue
			graph.connect_points(point_ids[cell], point_ids[neighbor])
	hide()


func is_valid_point(point: Vector2) -> bool:
	return point_ids.has(local_to_map(to_local(point)))


func get_simple_path(world_start: Vector2, world_end: Vector2) -> PackedVector2Array:
	if graph.get_point_count() == 0:
		return PackedVector2Array()
	var start_id := graph.get_closest_point(to_local(world_start))
	var end_id := graph.get_closest_point(to_local(world_end))
	var path := graph.get_point_path(start_id, end_id)
	for index in path.size():
		path[index] = to_global(path[index])
	return path
