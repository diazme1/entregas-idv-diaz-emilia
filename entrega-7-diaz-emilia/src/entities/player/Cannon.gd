extends Node2D

@onready var weapon_tip: Node2D = $WeaponTip
@onready var fx_anim: AnimationPlayer = $FXAnim

@export var projectile_scene: PackedScene

var projectile_container: Node
var fire_tween: Tween
var attack_mode := 0

var _tracking_fire: bool = false


func process_input() -> void:
	if _tracking_fire:
		look_at(get_global_mouse_position())


func fire(mode: int = 0) -> void:
	if _tracking_fire:
		return
	if fire_tween != null:
		fire_tween.kill()
	attack_mode = mode
	_tracking_fire = true
	look_at(get_global_mouse_position())

	fx_anim.play(&"fire")


func _fire() -> void:
	_tracking_fire = false
	var direction := global_position.direction_to(weapon_tip.global_position)
	var spread := [-0.21, 0.0, 0.21] if attack_mode == 1 else [0.0]
	for angle: float in spread:
		var projectile_instance := projectile_scene.instantiate()
		projectile_instance.damage = [2, 1, 5][attack_mode]
		if attack_mode == 2:
			projectile_instance.scale = Vector2(1.65, 1.65)
		projectile_container.add_child(projectile_instance)
		projectile_instance.initialize(weapon_tip.global_position, direction.rotated(angle))

	fire_tween = create_tween()


	var final_angle: float = (
		rotation +
		Vector2.LEFT.rotated(rotation).angle_to(Vector2.DOWN)
	)

	fire_tween.tween_property(
		self,
		"rotation",
		final_angle,
		0.5
	).set_delay(0.5)
