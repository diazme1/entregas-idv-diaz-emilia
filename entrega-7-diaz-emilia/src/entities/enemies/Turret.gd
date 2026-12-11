extends CharacterBody2D
class_name EnemyTurret

@onready var fire_position: Node2D = $FirePosition
@onready var fire_timer: Timer = $FireTimer
@onready var raycast: RayCast2D = $RayCast2D
@onready var body_anim: AnimatedSprite2D = $Body
@onready var idle_timer: Timer = $IdleTimer

@export var speed: float = 10.0
@export var max_speed: float = 100.0
@export var pathfinding_step_threshold: float = 5.0
@export var wander_radius: Vector2 = Vector2(10.0, 10.0)

@export var projectile_scene: PackedScene
@export var pathfinding: PathfindAstar

var target: Player
var projectile_container: Node
var path := PackedVector2Array()

var dead: bool = false
var hp := 4


func _ready() -> void:
	fire_timer.timeout.connect(fire)
	idle_timer.timeout.connect(_on_idle_timer_timeout)

	_play_animation(&"idle")


func initialize(turret_pos: Vector2, _projectile_container: Node) -> void:
	global_position = turret_pos
	self.projectile_container = _projectile_container
	idle_timer.start()


func fire() -> void:
	if is_instance_valid(target) and _sees_target():
		var proj_instance: Node = projectile_scene.instantiate()
		if projectile_container == null:
			projectile_container = get_parent()
		projectile_container.add_child(proj_instance)
		proj_instance.initialize(
			fire_position.global_position,
			fire_position.global_position.direction_to(target.global_position + Vector2(0, -8))
		)
		fire_timer.start()
		_play_animation(&"attack")


func _sees_target() -> bool:
	if not is_instance_valid(target) or target.dead:
		return false
	raycast.target_position = raycast.to_local(target.global_position + Vector2(0, -8))
	raycast.force_raycast_update()
	return raycast.get_collider() == target


func _physics_process(delta: float) -> void:
	if dead:
		return
	if _sees_target():
		path.clear()
		velocity = Vector2.ZERO
		body_anim.flip_h = target.global_position.x < global_position.x
		if body_anim.animation == &"walk_alert":
			_play_animation(&"idle_alert")
		if fire_timer.is_stopped():
			fire_timer.start()
		return
	fire_timer.stop()

	while not path.is_empty() and global_position.distance_to(path[0]) <= pathfinding_step_threshold:
		path.remove_at(0)
	if path.is_empty():
		if body_anim.animation in [&"walk", &"walk_alert"]:
			_play_animation(&"idle_alert" if is_instance_valid(target) else &"idle")
		velocity = Vector2.ZERO
		if idle_timer.is_stopped():
			idle_timer.start()
		return

	if body_anim.animation in [&"idle", &"idle_alert"]:
		_play_animation(&"walk_alert" if is_instance_valid(target) else &"walk")
	var direction := global_position.direction_to(path[0])
	var desired_speed := minf(max_speed, global_position.distance_to(path[0]) / delta)
	velocity = velocity.move_toward(direction * desired_speed, speed * 60.0 * delta)
	if absf(direction.x) > 0.1:
		body_anim.flip_h = direction.x < 0
	if move_and_slide() and global_position.distance_to(path[0]) > pathfinding_step_threshold:
		path.clear()


func notify_hit(damage: int = 1) -> void:
	if dead:
		return
	hp -= damage
	if hp > 0:
		body_anim.modulate = Color(1.0, 0.64, 0.57)
		create_tween().tween_property(body_anim, "modulate", Color.WHITE, 0.15)
		return
	var was_alert := is_instance_valid(target)
	dead = true
	target = null
	fire_timer.stop()
	idle_timer.stop()
	velocity = Vector2.ZERO
	set_deferred(&"collision_layer", 0)
	if was_alert:
		_play_animation(&"die_alert")
	else:
		_play_animation(&"die")


func _remove() -> void:
	get_parent().remove_child(self)
	queue_free()


func _on_detection_area_body_entered(body: Node2D) -> void:
	if target == null and not dead and body is Player and not body.dead:
		target = body as Player

		_play_animation(&"alert")


func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == target && !dead:
		target = null
		fire_timer.stop()

		_play_animation(&"go_normal")


func _on_animation_finished() -> void:
	match body_anim.animation:
		&"alert":
			_play_animation(&"idle_alert")
		&"go_normal":
			_play_animation(&"idle")
		&"fire", &"attack":
			_play_animation(&"alert")
		&"die", &"die_alert":
			call_deferred(&"_remove")


func _play_animation(animation: StringName) -> void:
	if body_anim.sprite_frames.has_animation(animation):
		body_anim.play(animation)

func _on_idle_timer_timeout() -> void:
	if not dead and not _sees_target() and pathfinding != null:
		var random_target: Vector2 = global_position + Vector2(
			randf_range(-wander_radius.x, wander_radius.x),
			randf_range(-wander_radius.y, wander_radius.y)
		)
		path = pathfinding.get_simple_path(global_position, random_target)
