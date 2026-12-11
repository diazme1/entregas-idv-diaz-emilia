extends Area2D

signal reached

@onready var portal: AnimatedSprite2D = $Portal

var won: bool = false


func _ready() -> void:
	portal.play("idle")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if won or not body is Player or body.dead:
		return
	won = true
	portal.play("open")
	reached.emit()


func _on_portal_animation_finished() -> void:
	if portal.animation == "open":
		portal.play("idle_open")
