extends Node2D

signal changed(weapon: String, mana: float, stamina: float)
signal attacked

const SWORD := preload("res://assets/textures/player/hoja_umbral.png")
const WEAPONS := ["Bastón", "Espada"]
const ATTACKS := [&"fire_weapon", &"alternate_attack", &"special_attack"]
const MANA_COST := [2.0, 3.0, 6.0]
const STAMINA_COST := [2.0, 4.0, 7.0]

var player: Player
var staff: Node
var blade: Sprite2D
var owned: Array[int] = []
var selected := -1
var mana := 12.0
var stamina := 12.0
var cooldown := 0.0
var slash_time := 0.0
var slash_angle := 0.0
var slash_radius := 0.0
var slash_width := 0.0
var displayed_mana := -1
var displayed_stamina := -1


func setup(character: Player, cannon: Node) -> void:
	player = character
	staff = cannon
	staff.hide()
	position = Vector2(0, -9)
	z_index = 3
	blade = Sprite2D.new()
	blade.texture = SWORD
	blade.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	blade.position = Vector2(7, 3)
	blade.hide()
	add_child(blade)


func unlock(weapon_id: int) -> void:
	if owned.has(weapon_id):
		return
	owned.append(weapon_id)
	_select(owned.size() - 1)


func _select(index: int) -> void:
	selected = posmod(index, owned.size())
	staff.visible = owned[selected] == 0
	blade.visible = owned[selected] == 1
	_report()


func _report() -> void:
	displayed_mana = ceili(mana)
	displayed_stamina = ceili(stamina)
	var name_text: String = WEAPONS[owned[selected]] if selected >= 0 else "Buscá un arma"
	changed.emit(name_text, mana, stamina)


func _physics_process(delta: float) -> void:
	if player.dead:
		return
	cooldown = maxf(0, cooldown - delta)
	mana = minf(12.0, mana + 3.3 * delta)
	stamina = minf(12.0, stamina + 4.1 * delta)
	if slash_time > 0:
		slash_time = maxf(0, slash_time - delta)
		queue_redraw()
	if displayed_mana != ceili(mana) or displayed_stamina != ceili(stamina):
		_report()
	if selected < 0:
		return

	if Input.is_action_just_pressed(&"weapon_next"):
		_select(selected + 1)
	elif Input.is_action_just_pressed(&"weapon_prev"):
		_select(selected - 1)
	staff.process_input()
	if blade.visible:
		var facing := signf(player.body_pivot.scale.x)
		blade.position.x = 7.0 * facing
		blade.flip_h = facing < 0.0
		var resting_angle := -PI / 4.0 if facing > 0.0 else -3.0 * PI / 4.0
		blade.rotation = (slash_angle - resting_angle) if slash_time > 0.0 else 0.0
		blade.position.y = -2.0 if slash_time > 0.0 else 3.0
	if cooldown > 0:
		return
	for attack_id in ATTACKS.size():
		if Input.is_action_just_pressed(ATTACKS[attack_id]):
			_attack(attack_id)
			return


func _attack(attack_id: int) -> void:
	if owned[selected] == 0:
		var cost: float = MANA_COST[attack_id]
		if mana < cost:
			return
		mana -= cost
		staff.fire(attack_id)
		cooldown = [0.29, 0.37, 0.54][attack_id]
	else:
		var cost: float = STAMINA_COST[attack_id]
		if stamina < cost:
			return
		stamina -= cost
		_swing(attack_id)
		cooldown = [0.2, 0.34, 0.5][attack_id]
	attacked.emit()
	_report()


func _swing(attack_id: int) -> void:
	var aim := global_position.direction_to(get_global_mouse_position())
	if aim == Vector2.ZERO:
		aim = Vector2.LEFT if player.body_pivot.scale.x < 0 else Vector2.RIGHT
	slash_angle = aim.angle()
	slash_radius = [39.0, 61.0, 105.0][attack_id]
	slash_width = [1.15, 1.42, 0.72][attack_id]
	slash_time = 0.19
	queue_redraw()

	var area := CircleShape2D.new()
	area.radius = slash_radius
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = area
	query.transform = Transform2D(0, global_position)
	query.collision_mask = 4
	var space := get_world_2d().direct_space_state
	for hit: Dictionary in space.intersect_shape(query, 32):
		var enemy := hit.collider as EnemyTurret
		if enemy == null or enemy.dead:
			continue
		var center := enemy.global_position + Vector2(0, -10)
		if absf(aim.angle_to(global_position.direction_to(center))) > slash_width:
			continue
		var wall := PhysicsRayQueryParameters2D.create(global_position, center, 1)
		if space.intersect_ray(wall).is_empty():
			enemy.notify_hit([2, 3, 5][attack_id])


func _draw() -> void:
	if slash_time <= 0:
		return
	var alpha := slash_time / 0.19
	draw_arc(Vector2.ZERO, slash_radius * (1.0 - alpha * 0.65), slash_angle - slash_width,
		slash_angle + slash_width, 28, Color(0.56, 1, 0.83, alpha), 3, true)
