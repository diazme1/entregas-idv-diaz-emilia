
extends Node2D

@onready var lifetime_timer: Timer = $LifetimeTimer
@onready var hitbox: Area2D = $Hitbox
@onready var projectile_animations: AnimationPlayer = $ProjectileAnimations

@export var VELOCITY: float = 800.0

@export var damage := 1

var direction: Vector2
var spent := false


func initialize(spawn_position: Vector2, shoot_direction: Vector2) -> void:
	self.direction = shoot_direction
	global_position = spawn_position
	rotation = direction.angle()
	lifetime_timer.timeout.connect(_on_lifetime_timer_timeout)
	lifetime_timer.start()


	projectile_animations.play(&"fire_start")
	projectile_animations.queue(&"fire_loop")


func _physics_process(delta: float) -> void:
	position += direction * VELOCITY * delta


func _on_lifetime_timer_timeout() -> void:
	remove()


func remove() -> void:
	spent = true
	lifetime_timer.stop()
	hitbox.set_deferred(&"monitoring", false)
	set_physics_process(false)

	projectile_animations.play(&"hit")


func _remove() -> void:
	get_parent().remove_child(self)
	queue_free()


func _on_hitbox_body_entered(body: Node2D) -> void:
	if spent:
		return
	if body.has_method(&"notify_hit"):
		body.notify_hit(damage)
	remove()
