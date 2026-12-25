class_name MovingPlatform
extends Node2D
## Carries the player back and forth along `travel`. The dots show the way.

const SPEED := 240.0
const DOT_STEP := 64.0

var travel := Vector2.ZERO

var _age := 0.0

@onready var _deck: AnimatableBody2D = $Deck


func _physics_process(delta: float) -> void:
	_age += delta
	_deck.position = travel * (0.5 - 0.5 * cos(_age * PI * SPEED / travel.length()))


func _draw() -> void:
	var dots := int(travel.length() / DOT_STEP)
	for i in dots + 1:
		draw_circle(travel * i / dots + Vector2(0, 20), 9.0 if i % dots == 0 else 6.0, Color(0.24, 0.29, 0.32, 0.35))
