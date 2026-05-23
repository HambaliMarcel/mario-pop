extends Area2D

## Star pickup — grants temporary invincibility and a speed boost.

const ScorePopup := preload("res://scripts/score_popup.gd")

@export var bob_amplitude := 6.0
@export var bob_speed := 3.5
@export var power_duration := 8.0
@export var score_bonus := 50

var _origin_y := 0.0
var _phase := 0.0
var _consumed := false

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	_origin_y = position.y
	monitoring = true
	body_entered.connect(_on_body_entered)
	if _sprite:
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.centered = true
		_sprite.scale = Vector2(ViewConfig.ART_SCALE * 0.9, ViewConfig.ART_SCALE * 0.9)


func _process(delta: float) -> void:
	if _consumed or _sprite == null:
		return
	_phase += delta
	_sprite.position.y = sin(_phase * bob_speed) * bob_amplitude
	_sprite.rotation = sin(_phase * 2.2) * 0.12


func _on_body_entered(body: Node2D) -> void:
	if _consumed or GameManager.state != "playing":
		return
	if not body.is_in_group("player"):
		return
	_consumed = true
	GameManager.activate_star_power(power_duration)
	GameManager.add_score(score_bonus)
	GameManager.play_sfx("coin")
	var root := get_tree().current_scene
	if root:
		ScorePopup.spawn(root, global_position, "STAR!", Color(1.0, 0.92, 0.35))
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.4, 1.4), 0.1)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(queue_free)
