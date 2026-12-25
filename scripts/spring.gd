extends Area2D
## Throws the player up.

const SPEED := 2500.0
const PRESSED := preload("res://assets/game/items/spring.png")
const RELEASED := preload("res://assets/game/items/sprung.png")

@onready var _sprite: Sprite2D = $Sprite


func touch(player: Player) -> void:
	if player.velocity.y < 0.0:
		return
	player.launch(SPEED)
	Sound.play("spring")
	_sprite.texture = RELEASED
	_sprite.scale = Vector2(0.8, 1.35)
	var tween := create_tween()
	tween.tween_property(_sprite, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_sprite.set_texture.bind(PRESSED))
