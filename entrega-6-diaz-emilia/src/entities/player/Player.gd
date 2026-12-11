extends CharacterBody2D
class_name Player


signal hit(amount: int)
signal healed(amount: int)
signal hp_changed(current_hp: int, max_hp: int)
signal died()

const Equipment := preload("res://src/entities/player/weapons/WeaponManager.gd")

@export var max_hp := 10

@onready var hp := max_hp
@onready var weapon_manager := Equipment.new()
@onready var weapon: Node = $"%Weapon"
@onready var body_animations: AnimationPlayer = $BodyAnimations
@onready var body_pivot: Node2D = $BodyPivot
@onready var floor_raycasts: Array = $FloorRaycasts.get_children()

@export var acceleration: float = 3750.0
@export var h_speed_limit: float = 300.0
@export var jump_speed: int = 500
@export var friction_weight: float = 6.25
@export var gravity: float = 625.0
@export var push_force: float = 80.0

var projectile_container: Node
var h_movement_direction: int = 0
var can_dash: bool = true

var dead: bool = false


func _ready() -> void:
	initialize()
	weapon_manager.setup(self, weapon)
	add_child(weapon_manager)


func initialize(_projectile_container: Node = get_parent()) -> void:
	self.projectile_container = _projectile_container
	weapon.projectile_container = projectile_container


func _handle_move_input(delta: float) -> void:
	h_movement_direction = int(
		Input.is_action_pressed(&"move_right")) - int(Input.is_action_pressed(&"move_left")
	)
	if h_movement_direction != 0:
		velocity.x = clamp(
			velocity.x + (h_movement_direction * acceleration * delta),
			-h_speed_limit,
			h_speed_limit
		)
		body_pivot.scale.x = 1 - 2 * float(h_movement_direction < 0)


func _handle_deacceleration(delta: float) -> void:
	velocity.x = lerp(velocity.x, 0.0, friction_weight * delta) if abs(velocity.x) > 1 else 0


func _apply_movement(delta: float) -> void:
	velocity.y += gravity * delta

	for i in get_slide_collision_count():
		var collision: KinematicCollision2D = get_slide_collision(i)
		if collision.get_collider() is RigidBody2D:
			var collision_normal: Vector2 = collision.get_normal()
			var velocity_alignment: float = float(
				collision_normal.dot(-velocity.normalized()) > 0.0
			)
			collision.get_collider().apply_central_impulse(
				-collision_normal.slerp(-velocity.normalized(), 0.5) * push_force * velocity_alignment
			)

	move_and_slide()
	if is_on_floor_raycasted():
		can_dash = true


func is_on_floor_raycasted() -> bool:
	var is_colliding: bool = is_on_floor()
	for raycast in floor_raycasts:
		raycast.force_raycast_update()
		is_colliding = is_colliding || raycast.is_colliding()
	return is_colliding


func notify_hit(amount: int = 1) -> void:
	hit.emit(amount)


func _handle_hit(amount: int = 1) -> void:
	if dead:
		return
	hp = maxi(0, hp - amount)
	dead = hp == 0
	hp_changed.emit(hp, max_hp)
	if not dead:
		body_pivot.modulate = Color(1, 0.62, 0.61)
		create_tween().tween_property(body_pivot, "modulate", Color.WHITE, 0.22)


func _remove() -> void:
	set_physics_process(false)
	$StateMachine.set_active(false)
	collision_layer = 0


func _play_animation(animation: StringName) -> void:
	if body_animations.has_animation(animation):
		body_animations.play(animation)
