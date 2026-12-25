class_name Enemy
extends Area2D
## Walks or flies between two points. A stomp or star power defeats it; a saw can not be stomped.

signal defeated

const GRAVITY := 4200.0
## A stomp comes from at least this much above the enemy's feet.
const STOMP_LINE := 24.0

@export var speed := 140.0
@export var can_be_stomped := true
@export var flies := false

## Where it turns around.
var left := 0.0
var right := 0.0

var _direction := -1.0
var _age := 0.0
var _is_defeated := false
var _fall := Vector2.ZERO

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _rest := _sprite.position


func _physics_process(delta: float) -> void:
	_age += delta
	if _is_defeated:
		_fall.y += GRAVITY * delta
		position += _fall * delta
		_sprite.rotation += signf(_fall.x) * 5.0 * delta
		return
	position.x = clampf(position.x + _direction * speed * delta, left, right)
	if position.x == left:
		_direction = 1.0
	elif position.x == right:
		_direction = -1.0
	_sprite.flip_h = _direction > 0.0
	if flies:
		_sprite.position.y = _rest.y + sin(_age * 4.0) * 16.0


func touch(player: Player) -> void:
	if _is_defeated:
		return
	if player.star_left > 0.0:
		_defeat(player)
	elif can_be_stomped and _is_stomp(player):
		player.bounce()
		_defeat(player)
	else:
		player.hurt(global_position)


## A fast fall can go deep into the enemy within one physics tick, so what counts is where the
## player was one tick ago.
func _is_stomp(player: Player) -> bool:
	var feet_before := player.position.y - player.velocity.y * get_physics_process_delta_time()
	return player.velocity.y > 0.0 and not player.is_on_floor() and feet_before < position.y - STOMP_LINE


## Shows the dead sprite upside down, hops and drops out of the level.
func _defeat(player: Player) -> void:
	_is_defeated = true
	z_index = 2
	_sprite.play("dead")
	_sprite.flip_v = true
	_fall = Vector2(260.0 * (1.0 if position.x >= player.position.x else -1.0), -900.0)
	Sound.play("stomp")
	defeated.emit()
	get_tree().create_timer(1.5, false).timeout.connect(queue_free)
