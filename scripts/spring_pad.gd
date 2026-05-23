extends Area2D

## Bounce pad — launches the player upward when stepped on.

@export var bounce_velocity := -560.0
@export var squash_amount := 0.65

var _squashing := false

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	monitoring = true
	body_entered.connect(_on_body_entered)
	if _sprite:
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.centered = true
		_sprite.scale = Vector2(ViewConfig.ART_SCALE, ViewConfig.ART_SCALE)


func _on_body_entered(body: Node2D) -> void:
	if GameManager.state != "playing":
		return
	if not body.is_in_group("player"):
		return
	if not ("velocity" in body):
		return
	var v: Vector2 = body.get("velocity") as Vector2
	if v.y > -80.0:
		v.y = bounce_velocity
		body.set("velocity", v)
		GameManager.play_sfx("jump")
		_play_squash()


func _play_squash() -> void:
	if _squashing or _sprite == null:
		return
	_squashing = true
	var tween := create_tween()
	tween.tween_property(_sprite, "scale:y", ViewConfig.ART_SCALE * squash_amount, 0.08)
	tween.tween_property(_sprite, "scale:y", ViewConfig.ART_SCALE, 0.12)
	tween.tween_callback(func() -> void: _squashing = false)
