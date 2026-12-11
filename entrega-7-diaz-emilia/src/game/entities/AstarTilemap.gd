class_name PathfindAstar extends TileMapLayer


@export_enum("Horizontals Only", "Horizontals & Diagonals") var connection_type: int

@onready var _astar_object: AStar2D = AStar2D.new()
@onready var _map_limits: Rect2i = get_used_rect()

@onready var _painted_walkable_cells: Array[Vector2i] = get_used_cells_by_id(0)
@onready var _half_cell_size: Vector2 = tile_set.tile_size / 2.0


func is_valid_point(point: Vector2) -> bool:
	return _astar_object.has_point(
		_calculate_point_index(
			local_to_map(
				to_local(point)
			)
		)
	)


func get_simple_path(world_start: Vector2, world_end: Vector2) -> PackedVector2Array:
	var local_start_position: Vector2i = local_to_map(to_local(world_start))
	var local_end_position: Vector2i = local_to_map(to_local(world_end))

	var closest_start_point: int = _astar_object.get_closest_point(local_start_position)
	var closest_end_point: int = _astar_object.get_closest_point(local_end_position)
	if closest_start_point == -1 or closest_end_point == -1:
		return PackedVector2Array()

	var point_path: PackedVector2Array = _astar_object.get_point_path(
		closest_start_point,
		closest_end_point
	)

	var path_world: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in point_path:
		var point_world: Vector2 = to_global(
			Vector2(
				to_global(map_to_local(point))
			) + _half_cell_size
		)
		path_world.append(point_world)
	return path_world


func _ready():
	_astar_add_walkable_cells(_painted_walkable_cells)
	if connection_type:
		_astar_connect_walkable_cells_diagonal(_painted_walkable_cells)
	else:
		_astar_connect_walkable_cells(_painted_walkable_cells)
	hide()


func _astar_add_walkable_cells(walkable_cells: Array[Vector2i]) -> void:
	for point: Vector2i in walkable_cells:
		var point_index: int = _calculate_point_index(point)
		_astar_object.add_point(point_index, point)


func _astar_connect_walkable_cells(points_array: Array[Vector2i]) -> void:
	for point: Vector2i in points_array:
		var point_index: int = _calculate_point_index(point)
		var points_relative: Array[Vector2i] = [
			Vector2i(point.x + 1, point.y),
			Vector2i(point.x - 1, point.y),
			Vector2i(point.x, point.y + 1),
			Vector2i(point.x, point.y - 1)]
		for point_relative: Vector2i in points_relative:
			var point_relative_index: int = _calculate_point_index(point_relative)
			if not _astar_object.has_point(point_relative_index):
				continue
			_astar_object.connect_points(point_index, point_relative_index, false)


func _astar_connect_walkable_cells_diagonal(points_array: Array[Vector2i]) -> void:
	for point: Vector2i in points_array:
		var point_index: int = _calculate_point_index(point)
		for local_y: int in range(3):
			for local_x: int in range(3):
				var point_relative: Vector2i = Vector2i(
					point.x + local_x - 1,
					point.y + local_y - 1
				)
				var point_relative_index: int = _calculate_point_index(point_relative)
				if (
					point_relative == point or
					not _astar_object.has_point(point_relative_index)
				):
					continue
				_astar_object.connect_points(point_index, point_relative_index, false)


func _calculate_point_index(point: Vector2i) -> int:
	var relative_point: Vector2i = point - _map_limits.position
	return int(relative_point.y * _map_limits.size.x + relative_point.x)
