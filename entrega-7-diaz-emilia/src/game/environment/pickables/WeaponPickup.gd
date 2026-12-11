extends Node2D


@onready var weapon_icon: TextureRect = $"%WeaponIcon"
@onready var pickup_animation: AnimationPlayer = $PickupAnimation

@export var weapon_scene: PackedScene
@export var tutorial_name: String
@export var attacks: PackedStringArray

var picked: bool = false


func _ready() -> void:
	var weapon: AbstractWeapon = weapon_scene.instantiate()
	weapon_icon.texture = weapon.weapon_icon
	weapon.queue_free()
	pickup_animation.play("idle")


func _on_PickupArea_body_entered(body: Node) -> void:
	if body is Player and body.hp > 0 and not picked:
		picked = true
		var known: bool = body.weapon_manager.existing_weapons.has(weapon_scene)
		body.add_weapon(weapon_scene)
		GameState.notify_weapon_picked(weapon_scene)
		weapon_icon.hide()
		if not known:
			GameAudio.play_at(&"pickup", body, -4.0)
			GameState.weapon_tutorial.emit(tutorial_name, attacks)
