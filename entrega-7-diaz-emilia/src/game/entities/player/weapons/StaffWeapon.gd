extends AbstractWeapon


@onready var weapon_tip: Node2D = $WeaponTip
@onready var fx_anim: AnimationPlayer = $FXAnim

@export var projectile_scenes: Array[PackedScene]
@export var mana_drain: PackedFloat32Array = PackedFloat32Array([2.0, 1.0, 5.0])

@export var anim_map: Dictionary[AbstractWeapon.ATT_TYPE, StringName] = {
	ATT_TYPE.PRIMARY: &"bolt",
	ATT_TYPE.SECONDARY: &"wind",
	ATT_TYPE.SPECIAL: &"fire"
}

var aim_point: Vector2
var fire_tween: Tween

var character: Player
var charge := 1.0


func enter() -> void:
	super.enter()
	fx_anim.play("RESET")
	await fx_anim.animation_finished
	rotation = deg_to_rad(-90)


func exit() -> void:
	super.exit()
	if fire_tween:
		fire_tween.kill()
	fx_anim.play("RESET")
	await fx_anim.animation_finished
	rotation = deg_to_rad(-90)


func update_weapon(_delta: float, p_character: Node, can_attack: bool = true) -> void:
	var player := p_character as Player
	var current_charge := clampf(player.mana / player.max_mana, 0.0, 1.0)
	if not is_equal_approx(current_charge, charge):
		charge = current_charge
		queue_redraw()
	if fx_anim.is_playing():
		rotation = (aim_point - global_position).angle()
	elif can_attack:
		for input in input_map.keys():
			if (
				Input.is_action_just_pressed(input) &&
				p_character.mana >= mana_drain[input_map[input]]
			):
				attack(input_map[input])
				self.character = p_character


func attack(type: int) -> void:
	if fire_tween != null:
		fire_tween.kill()
	fx_anim.play(anim_map[type])
	aim_point = get_global_mouse_position()


func _fire(type: int) -> void:
	var cue: StringName = &"wind" if type == ATT_TYPE.SECONDARY else &"spell"
	GameAudio.play_at(cue, self, -4.0)
	var projectile_instance: Node = projectile_scenes[type].instantiate()
	projectile_container.add_child(projectile_instance)
	projectile_instance.initialize(
		weapon_tip.global_position,
		global_position.direction_to(weapon_tip.global_position))

	character.sum_mana(-mana_drain[type])
	fire_tween = create_tween()


	var final_angle: float = rotation + Vector2.LEFT.rotated(rotation).angle_to(Vector2.DOWN)

	fire_tween.tween_property(self, "rotation", final_angle, 0.5).set_delay(0.5)

func _draw() -> void:
	if not is_instance_valid(weapon_tip) or charge <= 0.0:
		return
	var crystal := weapon_tip.position
	draw_circle(crystal, 1.0 + 2.4 * charge, Color(0.48, 0.91, 1.0, charge * 0.66))
	draw_circle(crystal, 0.8 + 0.6 * charge, Color(0.77, 0.97, 1.0, charge))
