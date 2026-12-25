class_name Checkpoint
extends Area2D
## The player comes back here after a fall. The flag goes up on the first touch.

signal reached

var _is_up := false

@onready var _flag: AnimatedSprite2D = $Flag


func touch(_player: Player) -> void:
	if _is_up:
		return
	_is_up = true
	_flag.play("up")
	_flag.scale = Vector2(0.7, 1.3)
	create_tween().tween_property(_flag, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sound.play("checkpoint")
	Effects.sparkle(get_parent(), position + Vector2(30, -96), Color("7fd4ff"))
	reached.emit()
