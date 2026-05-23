extends Node2D

const ScorePopup := preload("res://scripts/score_popup.gd")

@export var patrol_distance := 120.0
@export var speed := 95.0
@export var damage_per_tick := 12
@export var tick_interval := 0.4
## Player falling at least this fast (downward) when overlapping this enemy is
## treated as a Mario-style stomp: enemy dies, player bounces, no damage taken.
@export var stomp_min_fall_speed := 60.0
@export var stomp_bounce_velocity := -360.0
@export var stomp_score := 100

var _origin_x := 0.0
var _direction := 1.0
var _cooldown := 0.0
var _dead := false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _hitbox: Area2D = $Hitbox


func _ready() -> void:
	_origin_x = global_position.x
	_sprite.texture = preload("res://assets/game/enemies/bee.png")


func _process(delta: float) -> void:
	if _dead or GameManager.state != "playing":
		return

	global_position.x += speed * _direction * delta
	if global_position.x > _origin_x + patrol_distance:
		_direction = -1.0
		_sprite.flip_h = true
	elif global_position.x < _origin_x - patrol_distance:
		_direction = 1.0
		_sprite.flip_h = false

	_cooldown = maxf(0.0, _cooldown - delta)


func _on_hitbox_body_entered(body: Node2D) -> void:
	if _dead or GameManager.state != "playing":
		return
	if not body.is_in_group("player"):
		return

	# Classic stomp: player descending faster than `stomp_min_fall_speed` AND
	# clearly above the enemy → kill enemy, bounce player, award score.
	var stomped := false
	var player_velocity_y: float = 0.0
	if "velocity" in body:
		player_velocity_y = (body.get("velocity") as Vector2).y
	var player_above := body.global_position.y < global_position.y - 8.0
	if player_velocity_y >= stomp_min_fall_speed and player_above:
		stomped = true

	if stomped:
		_die_from_stomp(body)
		return

	if _cooldown <= 0.0 and body.has_method("receive_damage"):
		body.receive_damage(damage_per_tick)
		_cooldown = tick_interval


func _die_from_stomp(player: Node) -> void:
	if _dead:
		return
	_dead = true
	if player and "velocity" in player:
		var v: Vector2 = player.get("velocity") as Vector2
		v.y = stomp_bounce_velocity
		player.set("velocity", v)
	GameManager.play_sfx("land")
	if GameManager.has_method("add_score"):
		GameManager.add_score(stomp_score)
		var root := get_tree().current_scene
		if root:
			ScorePopup.spawn(root, global_position, "+%d" % stomp_score, Color(1.0, 0.55, 0.35))
	_sprite.modulate = Color(1.0, 0.5, 0.5, 0.85)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.0, 0.2), 0.12)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.18)
	tween.tween_callback(queue_free)
