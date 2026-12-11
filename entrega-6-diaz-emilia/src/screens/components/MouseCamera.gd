extends Camera2D


@export var movement_strength: float


func _process(_delta: float) -> void:
	global_position = get_global_mouse_position() * movement_strength
