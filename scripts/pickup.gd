class_name Pickup
extends Area2D
## A coin, a gem or the star. The level decides what it is worth.

signal taken

## "coin", "gem" or "star"; also the name of its sound.
@export var kind := "coin"
@export var spins := false
@export var glow := Color.WHITE

var _age := 0.0

@onready var _sprite: Sprite2D = $Sprite
@onready var _rest := _sprite.position


func _ready() -> void:
	_age = position.x * 0.004


func _physics_process(delta: float) -> void:
	_age += delta
	_sprite.position.y = _rest.y + sin(_age * 3.2) * 7.0
	if spins:
		_sprite.scale.x = lerpf(0.3, 1.0, absf(cos(_age * 2.6)))


func touch(_player: Player) -> void:
	if is_queued_for_deletion():
		return
	Sound.play(kind)
	Effects.sparkle(get_parent(), position + _rest, glow)
	taken.emit()
	queue_free()
