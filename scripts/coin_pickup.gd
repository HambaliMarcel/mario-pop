extends Area2D

const ScorePopup := preload("res://scripts/score_popup.gd")

## Classic platformer coin. Self-spinning sprite that grants score + coin
## count when the player overlaps it, then plays a quick fade-up before
## removing itself. Designed to be spawned dynamically by `level_builder.gd`.

@export var bob_amplitude := 5.0
@export var bob_speed := 4.0
@export var spin_period := 1.2

var _origin_y: float = 0.0
var _phase: float = 0.0
var _consumed := false

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	_origin_y = position.y
	monitoring = true
	body_entered.connect(_on_body_entered)
	if _sprite:
		_sprite.texture = preload("res://assets/game/items/coinGold.png")
		_sprite.centered = true
		_sprite.scale = Vector2(ViewConfig.ART_SCALE, ViewConfig.ART_SCALE)
		_sprite.position = Vector2(0.0, -10.0)
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	if _consumed:
		return
	_phase += delta
	if _sprite:
		_sprite.position.y = sin(_phase * bob_speed) * bob_amplitude
		var s := absf(cos(_phase * TAU / spin_period))
		_sprite.scale.x = lerpf(0.25, 0.55, s)


func _on_body_entered(body: Node2D) -> void:
	if _consumed:
		return
	if not body.is_in_group("player"):
		return
	_consumed = true
	if GameManager.has_method("collect_coin"):
		GameManager.collect_coin()
	var root := get_tree().current_scene
	if root:
		ScorePopup.spawn(root, global_position, "+%d" % GameManager.COIN_VALUE)
	var tween := create_tween()
	tween.tween_property(self, "position:y", _origin_y - 36.0, 0.22)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.22)
	tween.tween_callback(queue_free)
