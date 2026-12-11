extends CharacterBody2D
class_name Player


signal hit(amount: int)
@warning_ignore("unused_signal")
signal healed(amount: int)
signal hp_changed(current_hp: int, max_hp: int)
signal mana_changed(current_mana, max_mana)
signal stamina_changed(current_stamina, max_stamina)
@warning_ignore("unused_signal")
signal died()

@onready var weapon_manager: Node = $WeaponManager
@onready var body_animations: AnimationPlayer = $BodyAnimations
@onready var body_pivot: Node2D = $BodyPivot
@onready var body: Sprite2D = %Body
@onready var floor_raycasts: Array = $FloorRaycasts.get_children()

@export var acceleration: float = 3750.0
@export var h_speed_limit: float = 300.0
@export var jump_speed: int = 500
@export var friction_weight: float = 6.25
@export var gravity: float = 625.0
@export var push_force: float = 80.0

@export var max_hp: int = 10
var hp: int = max_hp

@export var max_mana: float = 5.0
var mana: float = max_mana

@export var mana_recovery_time: float = 5.0
@export var mana_recovery_delay: float = 1.0

@export var max_stamina: float = 10.0
var stamina: float = max_stamina

@export var stamina_recovery_time: float = 5.0
@export var stamina_recovery_delay: float = 0.5

var projectile_container: Node
var h_movement_direction: int = 0
var step_distance := 0.0

var dead: bool = false


func _ready() -> void:
	initialize()


func initialize(_projectile_container: Node = get_parent()) -> void:
	self.projectile_container = _projectile_container
	weapon_manager.projectile_container = projectile_container
	for weapon_scene in GameState.weapons_stash:
		add_weapon(weapon_scene)
	GameState.set_current_player(self)


func add_weapon(weapon_scene: PackedScene) -> void:
	weapon_manager.add_weapon(weapon_scene)


func _process_input() -> void:
	var jump: bool = Input.is_action_just_pressed(&"jump")
	if jump && is_on_floor_raycasted():
		velocity.y -= jump_speed


func _handle_weapon_actions(delta: float, can_attack: bool = true) -> void:
	weapon_manager.update_weapon(delta, self, can_attack)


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

	var before := global_position
	var fall_speed := velocity.y
	var was_grounded := is_on_floor()
	move_and_slide()
	if hp <= 0 or not is_on_floor():
		step_distance = 0.0
		return
	if not was_grounded and fall_speed > 100.0:
		GameAudio.play_at(&"land", self, -3.0)
		step_distance = 0.0
		return
	step_distance += absf(global_position.x - before.x)
	if step_distance >= 30.0:
		step_distance = fmod(step_distance, 30.0)
		GameAudio.play_at(&"footstep", self, -7.0)


func is_on_floor_raycasted() -> bool:
	var is_colliding: bool = is_on_floor()
	for raycast in floor_raycasts:
		raycast.force_raycast_update()
		is_colliding = is_colliding || raycast.is_colliding()
	return is_colliding


func notify_hit(amount: int = 1) -> void:
	hit.emit(amount)


func sum_hp(amount: int) -> void:
	var previous := hp
	hp = clampi(hp + amount, 0, max_hp)
	if hp < previous:
		GameAudio.mark_combat()
		if hp == 0:
			GameAudio.play_at(&"death", self, -2.0, true)
		else:
			GameAudio.play_at(&"hurt", self, -2.0)
	hp_changed.emit(hp, max_hp)


var mana_regen_tween: Tween

func sum_mana(amount: float) -> void:
	_update_passive_prop(
		clamp(mana + amount, 0.0, max_mana),
		max_mana,
		&"mana",
		mana_changed
	)
	if mana < max_mana:
		if mana_regen_tween:
			mana_regen_tween.kill()
		mana_regen_tween = create_tween()
		var duration: float = (max_mana - mana) * mana_recovery_time / max_mana
		mana_regen_tween.tween_method(
			_update_passive_prop.bind(max_mana, &"mana", mana_changed),
			mana, max_mana, duration,
		).set_delay(mana_recovery_delay)


var stamina_regen_tween: Tween

func sum_stamina(amount: float) -> void:
	_update_passive_prop(
		clamp(stamina + amount, 0.0, max_stamina),
		max_stamina,
		&"stamina",
		stamina_changed
	)
	if stamina < max_stamina:
		if stamina_regen_tween:
			stamina_regen_tween.kill()
		stamina_regen_tween = create_tween()
		var duration: float = (max_stamina - stamina) * stamina_recovery_time / max_stamina
		stamina_regen_tween.tween_method(
			_update_passive_prop.bind(max_stamina, &"stamina", stamina_changed),
			stamina,
			max_stamina,
			duration
		).set_delay(stamina_recovery_delay)


func _update_passive_prop(
	amount: float,
	max_amount: float,
	property: StringName,
	updated_signal: Signal
) -> void:
	set(property, amount)
	updated_signal.emit(amount, max_amount)


func _remove() -> void:
	set_physics_process(false)
	collision_layer = 0


func _play_animation(animation: StringName) -> void:
	if body_animations.has_animation(animation):
		body_animations.play(animation)
