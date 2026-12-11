extends Control

@onready var hp_progress_1: TextureProgressBar = %HpProgress1
@onready var hp_progress_2: TextureProgressBar = %HpProgress2
@onready var mana_progress: TextureProgressBar = %ManaProgress
@onready var stamina_progress: TextureProgressBar = %StaminaProgress
@onready var tutorial: PanelContainer = $Tutorial
@onready var tutorial_text: Label = $Tutorial/Text

var tutorial_timer: Timer


func _ready() -> void:
	mana_progress.texture_progress = _fill(Color("#63d1e9"))
	stamina_progress.texture_progress = _fill(Color("#8fd271"))
	tutorial_timer = Timer.new()
	tutorial_timer.one_shot = true
	tutorial_timer.wait_time = 7.0
	add_child(tutorial_timer)
	tutorial_timer.timeout.connect(tutorial.hide)
	GameState.current_player_changed.connect(_on_current_player_changed)
	GameState.weapon_tutorial.connect(_show_weapon_tutorial)
	if is_instance_valid(GameState.current_player):
		_on_current_player_changed(GameState.current_player)


func _on_current_player_changed(player: Player) -> void:
	if player == null:
		return
	player.hp_changed.connect(_on_hp_changed)
	player.mana_changed.connect(_on_mana_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	_on_hp_changed(player.hp, player.max_hp)
	_on_mana_changed(player.mana, player.max_mana)
	_on_stamina_changed(player.stamina, player.max_stamina)


func _on_hp_changed(value: int, maximum: int) -> void:
	_update_meter(hp_progress_1, value, maximum)
	_update_meter(hp_progress_2, value, maximum)


func _on_mana_changed(value: float, maximum: float) -> void:
	_update_meter(mana_progress, value, maximum)


func _on_stamina_changed(value: float, maximum: float) -> void:
	_update_meter(stamina_progress, value, maximum)


func _update_meter(meter: TextureProgressBar, value: float, maximum: float) -> void:
	meter.max_value = maximum
	meter.value = value


func _fill(color: Color) -> ImageTexture:
	var image := Image.create_empty(59, 9, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	image.fill_rect(Rect2i(2, 2, 55, 5), color.darkened(0.5))
	image.fill_rect(Rect2i(2, 3, 55, 2), color)
	image.fill_rect(Rect2i(2, 2, 55, 1), color.lightened(0.35))
	return ImageTexture.create_from_image(image)


func _show_weapon_tutorial(weapon: String, attacks: PackedStringArray) -> void:
	if attacks.size() != 3:
		return
	var lines := PackedStringArray([weapon])
	for index: int in attacks.size():
		var action := StringName("attack_weapon%d" % (index + 1))
		lines.append("%s  %s" % [Bindings.describe(action), attacks[index]])
	tutorial_text.text = "\n".join(lines)
	tutorial.show()
	tutorial_timer.start()
