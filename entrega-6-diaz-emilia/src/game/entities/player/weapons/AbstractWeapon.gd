@abstract
class_name AbstractWeapon extends Node2D


enum ATT_TYPE {
	PRIMARY,
	SECONDARY,
	SPECIAL
}

@export var weapon_icon: Texture
@export var input_map: Dictionary = {
	"attack_weapon1": ATT_TYPE.PRIMARY,
	"attack_weapon2": ATT_TYPE.SECONDARY,
	"attack_weapon3": ATT_TYPE.SPECIAL
}

var projectile_container: Node


func enter() -> void:
	show()


func exit() -> void:
	hide()


@abstract
func update_weapon(delta: float, character: Node, can_attack: bool = true) -> void
