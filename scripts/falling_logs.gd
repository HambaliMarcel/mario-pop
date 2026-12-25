class_name FallingLogs
extends StaticBody2D
## Holds for a moment, drops, and grows back.

const HOLD_TIME := 0.5
const AWAY_TIME := 2.6
const FALL := 700.0

@onready var _sprite: Sprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _rest := _sprite.position

var _is_busy := false


func step_on() -> void:
	if _is_busy:
		return
	_is_busy = true
	Sound.play("crack")
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for i in 6:
		tween.tween_property(_sprite, "position:x", _rest.x + (7.0 if i % 2 == 0 else -7.0), HOLD_TIME / 6.0)
	tween.tween_callback(_shape.set_disabled.bind(true))
	tween.tween_property(_sprite, "position:y", _rest.y + FALL, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(_sprite, "modulate:a", 0.0, 0.5)
	tween.tween_interval(AWAY_TIME)
	tween.tween_callback(_grow_back)


func _grow_back() -> void:
	_shape.disabled = false
	_is_busy = false
	_sprite.position = _rest
	_sprite.modulate.a = 1.0
	_sprite.scale = Vector2.ZERO
	create_tween().tween_property(_sprite, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
