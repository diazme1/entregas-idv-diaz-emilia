extends AbstractWeapon


@onready var attacks_anim: AnimationPlayer = $AttacksAnim
@onready var sword_pivot: Node2D = $SwordPivot
@onready var dash_raycast: RayCast2D = $DashRaycast
@onready var dash_line: Line2D = $DashLine
@onready var line_raycast: RayCast2D = $"%LineRaycast"

@export var projectile_scenes: Array[PackedScene]
@export var stamina_drain: PackedFloat32Array = PackedFloat32Array([1.0, 2.0, 7.0])
@export var anim_map: Dictionary[AbstractWeapon.ATT_TYPE, StringName] = {
	ATT_TYPE.PRIMARY: &"cut",
	ATT_TYPE.SECONDARY: &"far_cut",
	ATT_TYPE.SPECIAL: &"dash_cut"
}

@export var cut_damage: int = 3
@export var cut_push: float = 500.0
@export var extra_impulse: float = 50.0
@export var safety_shape: Shape2D
@export var dash_damage: int = 5

var aim_point: Vector2
var character: Player


func _ready() -> void:
	dash_line.points = [Vector2.ZERO, Vector2.ONE]


func enter() -> void:
	super.enter()
	attacks_anim.play(&"RESET")


func exit() -> void:
	super.exit()
	attacks_anim.play(&"RESET")


func update_weapon(_delta: float, p_character: Node, can_attack: bool = true) -> void:
	if attacks_anim.is_playing() && attacks_anim.current_animation != &"RESET":

		var direction: Vector2 = global_position.direction_to(aim_point)
		sword_pivot.scale.x = 1.0 - 2.0 * float(direction.x < 0)
		sword_pivot.rotation = direction.angle() + PI * float(direction.x < 0)
	elif can_attack:
		for input in input_map.keys():
			if (
				Input.is_action_just_pressed(input) &&
				p_character.stamina >= stamina_drain[input_map[input]]
			):
				attack(input_map[input])

				if input_map[input] == ATT_TYPE.PRIMARY:
					p_character.sum_stamina(-stamina_drain[ATT_TYPE.PRIMARY])

				self.character = p_character

	var mouse_pos: Vector2 = get_global_mouse_position()
	line_raycast.target_position = line_raycast.to_local(get_global_mouse_position())
	dash_line.points[1] = dash_line.to_local(
		line_raycast.get_collision_point() if line_raycast.is_colliding() else mouse_pos
		)


func attack(type: int) -> void:
	GameAudio.play_at(&"sword", self, -3.0)
	attacks_anim.play(anim_map[type])
	aim_point = get_global_mouse_position()


func _attack(type: int) -> void:
	var projectile_instance: Node = projectile_scenes[type].instantiate()
	projectile_container.add_child(projectile_instance)
	projectile_instance.initialize(
		global_position,
		global_position.direction_to(aim_point))
	character.sum_stamina(-stamina_drain[type])


func _attack_dash(type: int) -> void:
	aim_point = get_global_mouse_position()
	var final_point: Vector2 = aim_point

	dash_raycast.position = Vector2.ZERO
	dash_raycast.clear_exceptions()

	dash_raycast.target_position = dash_raycast.to_local(aim_point)
	dash_raycast.force_raycast_update()

	while dash_raycast.is_colliding():
		var collider = dash_raycast.get_collider()
		if collider.has_method(&"notify_hit"):
			collider.notify_hit(-dash_damage)
			dash_raycast.add_exception(collider)
			dash_raycast.global_position = dash_raycast.get_collision_point()
			dash_raycast.target_position = dash_raycast.to_local(aim_point)
			dash_raycast.force_raycast_update()
		else:
			final_point = dash_raycast.get_collision_point()
			final_point += dash_raycast.get_collision_normal() * 6.0
			break

	var cut_effect: Node = projectile_scenes[type].instantiate()
	projectile_container.add_child(cut_effect)
	cut_effect.initialize(
		global_position,
		final_point,
		global_position.direction_to(aim_point))


	var space_state: PhysicsDirectSpaceState2D = PhysicsServer2D.space_get_direct_state(get_world_2d().space)


	var shape_query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()

	shape_query.set_shape(safety_shape)
	shape_query.collision_mask = 0b00000000000000000001
	shape_query.transform = global_transform.translated(to_local(final_point + Vector2.UP * 4))
	shape_query.exclude = [character]

	var results: Array[Vector2] = space_state.collide_shape(shape_query, 4)

	var count: int = 0
	var target_count: int = int(global_position.distance_to(final_point))

	while !results.is_empty() && count < target_count:
		count += 1


		var normal: Vector2 = -dash_raycast.target_position.normalized()

		final_point += normal

		shape_query.transform = global_transform.translated(to_local(final_point))
		results = space_state.collide_shape(shape_query, 4)

	var vector_to_final: Vector2 = final_point - character.global_position

	aim_point += vector_to_final

	character.velocity = vector_to_final.normalized() * character.h_speed_limit
	_apply_cut_impulse()
	character.global_position = final_point
	character.sum_stamina(-stamina_drain[type])


func _apply_cut_impulse() -> void:
	character.velocity.x += global_position.direction_to(aim_point).x * extra_impulse


func _on_attacks_anim_animation_finished(_anim_name: StringName) -> void:
	attacks_anim.play(&"RESET")


func _on_cut_area_body_entered(body: Node2D) -> void:
	if body.has_method(&"notify_hit"):
		GameAudio.play_at(&"sword_hit", body, -5.0)
		body.notify_hit(-cut_damage)
	if &"velocity" in body && body is Node2D:
		body.velocity += global_position.direction_to(aim_point) * cut_push
