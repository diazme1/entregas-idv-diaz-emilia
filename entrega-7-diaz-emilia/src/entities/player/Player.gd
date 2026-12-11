extends CharacterBody2D
class_name Player


signal hit(amount: int)
signal healed(amount: int)
signal hp_changed(current_hp: int, max_hp: int)
signal died()

const Dust := preload("res://src/effects/Dust.gd")
const FLASH := preload("res://src/effects/JumpFlash.gdshader")
const JUMP_SOUND := preload("res://assets/audio/salto.wav")
const AIR_SOUND := preload("res://assets/audio/doble-salto.wav")
const LAND_SOUND := preload("res://assets/audio/caida.wav")
const ATTACK_SOUND := preload("res://assets/audio/ataque.wav")
const HIT_SOUND := preload("res://assets/audio/impacto.wav")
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
var air_jump_available := true
var coyote := 0.0
var jump_buffer := 0.0
var facing := 1.0
var squash := Vector2.ONE
var was_grounded := false
var cut_used := false
var impact_material: ShaderMaterial
var flash_tween: Tween

var dead: bool = false


func _ready() -> void:
	initialize()
	weapon_manager.setup(self, weapon)
	add_child(weapon_manager)
	weapon_manager.attacked.connect(_play_sound.bind(ATTACK_SOUND))
	impact_material = ShaderMaterial.new()
	impact_material.shader = FLASH
	$BodyPivot/Body.material = impact_material


func initialize(_projectile_container: Node = get_parent()) -> void:
	self.projectile_container = _projectile_container
	weapon.projectile_container = projectile_container


func _handle_move_input(delta: float) -> void:
	h_movement_direction = int(
		Input.is_action_pressed(&"move_right")) - int(Input.is_action_pressed(&"move_left")
	)
	if h_movement_direction != 0:
		var boost := 1.15 if not grounded() and absf(velocity.y) < 42.0 else 1.0
		velocity.x = clamp(
			velocity.x + (h_movement_direction * acceleration * boost * delta),
			-h_speed_limit,
			h_speed_limit
		)
		facing = float(h_movement_direction)


func _handle_deacceleration(delta: float) -> void:
	velocity.x = lerp(velocity.x, 0.0, friction_weight * delta) if abs(velocity.x) > 1 else 0


func _apply_movement(delta: float) -> void:
	if velocity.y < 0.0 and not cut_used and Input.is_action_just_released(&"jump"):
		velocity.y *= 0.60
		cut_used = true
	var gravity_scale := 1.18 if velocity.y > 42.0 else 1.0
	if not grounded() and absf(velocity.y) < 42.0:
		gravity_scale = 0.70
	velocity.y = minf(420.0, velocity.y + gravity * gravity_scale * delta)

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

	var fall_speed := velocity.y
	move_and_slide()
	if grounded():
		can_dash = true
		air_jump_available = true
		coyote = 0.10
		if not was_grounded and fall_speed > 95.0 and not dead:
			_land(fall_speed)
	was_grounded = grounded()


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
	_play_sound(HIT_SOUND)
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


func _physics_process(delta: float) -> void:
	coyote = maxf(0.0, coyote - delta)
	jump_buffer = maxf(0.0, jump_buffer - delta)
	squash = squash.lerp(Vector2.ONE, minf(1.0, 14.0 * delta))
	body_pivot.scale = Vector2(facing * squash.x, squash.y)


func grounded() -> bool:
	return velocity.y >= 0.0 and is_on_floor_raycasted()


func has_ground_jump() -> bool:
	return grounded() or coyote > 0.0


func queue_jump() -> void:
	jump_buffer = 0.13


func near_landing() -> bool:
	if velocity.y <= 50.0:
		return false
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + Vector2(0, 14), 1)
	return not get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func launch_jump(in_air: bool) -> void:
	coyote = 0.0
	jump_buffer = 0.0
	was_grounded = false
	cut_used = false
	if in_air:
		air_jump_available = false
	velocity.y = -jump_speed * (0.90 if in_air else 1.0)
	squash = Vector2(0.78, 1.25)
	_burst(10, 75.0, Color("#9ce7e3"))
	_flash(0.48 if in_air else 0.29)
	_play_sound(AIR_SOUND if in_air else JUMP_SOUND)
	_play_animation(&"jump")


func _land(speed: float) -> void:
	squash = Vector2(1.27, 0.72)
	_burst(12, 87.0, Color("#f3d5a7"))
	_play_sound(LAND_SOUND)
	if speed > 250.0:
		_flash(0.42)
		var camera := get_viewport().get_camera_2d()
		if camera != null and camera.has_method(&"kick"):
			camera.kick(clampf(speed / 420.0, 0.0, 1.0))


func _burst(quantity: int, power: float, color: Color) -> void:
	var dust := Dust.new()
	get_parent().add_child(dust)
	dust.global_position = global_position
	dust.burst(quantity, power, color)


func _flash(amount: float) -> void:
	if flash_tween != null:
		flash_tween.kill()
	impact_material.set_shader_parameter(&"flash", amount)
	flash_tween = create_tween()
	flash_tween.tween_property(impact_material, "shader_parameter/flash", 0.0, 0.18)


func _play_sound(stream: AudioStream) -> void:
	var audio := AudioStreamPlayer2D.new()
	audio.bus = &"Efectos"
	audio.stream = stream
	audio.pitch_scale = randf_range(0.94, 1.07)
	add_child(audio)
	audio.finished.connect(audio.queue_free)
	audio.tree_exiting.connect(audio.stop)
	audio.play()
