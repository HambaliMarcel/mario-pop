class_name Player
extends CharacterBody2D
## The hero. Runs, jumps twice, dashes. Touches things by itself: every physics tick it calls
## touch(player) on each thing that it overlaps.

signal was_hurt

const RUN_SPEED := 620.0
const RUN_ACCELERATION := 5400.0
const AIR_ACCELERATION := 3900.0
const STAR_RUN_SPEED := 760.0
const GRAVITY := 4400.0
const MAX_FALL_SPEED := 1750.0
const JUMP_SPEED := 1680.0
const AIR_JUMP_SPEED := 1450.0
## Letting go of the jump button early keeps only this part of the upward speed.
const SHORT_JUMP := 0.42
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.12
const DASH_SPEED := 1800.0
const DASH_TIME := 0.17
const DASH_PAUSE := 0.45
const BOUNCE_SPEED := 1250.0
const HIGH_BOUNCE_SPEED := 1750.0
const KNOCKBACK := Vector2(620, 950)
const STUN_TIME := 0.28
const PROTECT_TIME := 1.5
const STAR_TIME := 8.0

const STEP_TIME := 0.27
const GHOST_TIME := 0.035

## No control and no movement, for the moments when the level takes over.
var is_frozen := false
## No control, but hopping on the spot: the level is won.
var is_cheering := false
var facing := 1.0
var star_left := 0.0

var _coyote_left := 0.0
var _jump_buffer_left := 0.0
var _has_air_jump := true
var _is_jumping := false
var _has_dash := true
var _dash_left := 0.0
var _dash_pause_left := 0.0
var _stun_left := 0.0
var _protect_left := 0.0
var _step_left := 0.0
var _ghost_left := 0.0
var _age := 0.0

@onready var _body: Node2D = $Body
@onready var _sprite: AnimatedSprite2D = $Body/Sprite
@onready var _star_sparks: CPUParticles2D = $StarSparks
@onready var _touch: Area2D = $Touch


func _physics_process(delta: float) -> void:
	_age += delta
	var breath := 0.012 * sin(_age * 3.5)
	_body.scale = _body.scale.lerp(Vector2(1.0 - breath, 1.0 + breath), 1.0 - exp(-13.0 * delta))
	if is_frozen:
		return
	_count_down(delta)
	if is_cheering:
		_cheer(delta)
		return
	for thing in _touch.get_overlapping_areas():
		thing.touch(self)
	_move(delta)
	_animate(delta)


func is_protected() -> bool:
	return _protect_left > 0.0 or _dash_left > 0.0 or star_left > 0.0


## Loses a heart and is thrown away from `source`, unless protected.
func hurt(source: Vector2) -> void:
	if is_protected() or is_frozen or is_cheering:
		return
	velocity = Vector2(KNOCKBACK.x if position.x >= source.x else -KNOCKBACK.x, -KNOCKBACK.y)
	_is_jumping = false
	_stun_left = STUN_TIME
	protect()
	was_hurt.emit()


## Up again from a stomped enemy, higher with the jump button held.
func bounce() -> void:
	launch(HIGH_BOUNCE_SPEED if Input.is_action_pressed("jump") else BOUNCE_SPEED)


func launch(speed: float) -> void:
	velocity.y = -speed
	_is_jumping = false
	_has_air_jump = true
	_has_dash = true
	_dash_left = 0.0
	_coyote_left = 0.0
	_body.scale = Vector2(0.75, 1.3)


func start_star_power() -> void:
	star_left = STAR_TIME


## Puts the player down somewhere else, standing still.
func place(where: Vector2) -> void:
	position = where
	velocity = Vector2.ZERO
	star_left = 0.0
	_dash_left = 0.0
	_stun_left = 0.0
	_sprite.play("idle")
	reset_physics_interpolation()


func protect() -> void:
	_protect_left = PROTECT_TIME


## Out of the level, for the end of a run.
func drop_out() -> void:
	is_frozen = true
	z_index = 2
	_sprite.play("hurt")
	_sprite.modulate = Color.WHITE
	var tween := create_tween()
	tween.tween_property(self, "position:y", position.y - 190.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position:y", position.y + 1500.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _count_down(delta: float) -> void:
	_coyote_left -= delta
	_jump_buffer_left -= delta
	_dash_left -= delta
	_dash_pause_left -= delta
	_stun_left -= delta
	_protect_left -= delta
	star_left = maxf(star_left - delta, 0.0)


func _move(delta: float) -> void:
	var direction := signf(Input.get_axis("move_left", "move_right")) if _stun_left <= 0.0 else 0.0
	if is_on_floor():
		_coyote_left = COYOTE_TIME
		_has_air_jump = true
		_has_dash = true
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_left = JUMP_BUFFER
	if direction != 0.0 and _dash_left <= 0.0:
		facing = direction
	if _stun_left <= 0.0:
		if Input.is_action_just_pressed("dash"):
			_dash()
		if _jump_buffer_left > 0.0:
			_jump()
	if _dash_left > 0.0:
		velocity = Vector2(facing * DASH_SPEED, 0.0)
	else:
		_run_and_fall(direction, delta)
	var was_on_floor := is_on_floor()
	var fall_speed := velocity.y
	move_and_slide()
	if is_on_floor():
		if not was_on_floor and fall_speed > 300.0:
			_land(fall_speed)
		_step_on_logs()


func _cheer(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, RUN_ACCELERATION * delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)
	move_and_slide()
	_body.rotation = 0.0
	_sprite.modulate = Color.WHITE
	_sprite.play("cheer")
	if is_on_floor():
		velocity.y = -780.0
		_body.scale = Vector2(1.15, 0.85)


func _run_and_fall(direction: float, delta: float) -> void:
	var top_speed := STAR_RUN_SPEED if star_left > 0.0 else RUN_SPEED
	var acceleration := RUN_ACCELERATION if is_on_floor() else AIR_ACCELERATION
	if _stun_left > 0.0:
		acceleration = 0.0
	velocity.x = clampf(velocity.x, -top_speed, top_speed)
	velocity.x = move_toward(velocity.x, direction * top_speed, acceleration * delta)
	if _is_jumping and velocity.y < 0.0 and not Input.is_action_pressed("jump"):
		velocity.y *= SHORT_JUMP
		_is_jumping = false
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)


func _jump() -> void:
	if _coyote_left > 0.0:
		velocity.y = -JUMP_SPEED
		Sound.play("jump")
	elif _has_air_jump:
		_has_air_jump = false
		velocity.y = -AIR_JUMP_SPEED
		Sound.play("jump", 1.25)
	else:
		return
	_is_jumping = true
	_jump_buffer_left = 0.0
	_coyote_left = 0.0
	_dash_left = 0.0
	_body.scale = Vector2(0.78, 1.25)
	Effects.dust(get_parent(), position, 5)


func _dash() -> void:
	if not _has_dash or _dash_pause_left > 0.0:
		return
	_has_dash = false
	_is_jumping = false
	_dash_left = DASH_TIME
	_dash_pause_left = DASH_TIME + DASH_PAUSE
	_ghost_left = 0.0
	_body.scale = Vector2(1.35, 0.75)
	Sound.play("dash")
	Effects.dust(get_parent(), position, 6)


func _land(fall_speed: float) -> void:
	var weight := fall_speed / MAX_FALL_SPEED
	_body.scale = Vector2(1.0 + 0.24 * weight, 1.0 - 0.22 * weight)
	Sound.play("land")
	Effects.dust(get_parent(), position, 4 + int(6.0 * weight))


func _step_on_logs() -> void:
	for i in get_slide_collision_count():
		var logs := get_slide_collision(i).get_collider() as FallingLogs
		if logs:
			logs.step_on()


func _animate(delta: float) -> void:
	_sprite.flip_h = facing < 0.0
	_body.rotation = lerpf(_body.rotation, velocity.x / RUN_SPEED * 0.07, 0.25)
	if _stun_left > 0.0:
		_sprite.play("hurt")
	elif _dash_left > 0.0:
		_sprite.play("dash")
		_leave_ghosts(delta)
	elif not is_on_floor():
		_sprite.play("jump")
	elif absf(velocity.x) > 40.0:
		_sprite.play("run")
		_make_steps(delta)
	else:
		_sprite.play("idle")
	_sprite.modulate = _color()
	_star_sparks.emitting = star_left > 0.0


## Gold with star power, blinking while protected after a hit.
func _color() -> Color:
	if star_left > 1.5 or fmod(star_left, 0.3) > 0.15:
		return Color(1.5, 1.35, 0.7).lerp(Color.WHITE, 0.5 + 0.5 * sin(_age * 14.0))
	if _protect_left > 0.0 and _stun_left <= 0.0 and fmod(_protect_left, 0.18) > 0.09:
		return Color(1, 1, 1, 0.35)
	return Color.WHITE


func _make_steps(delta: float) -> void:
	_step_left -= delta
	if _step_left <= 0.0:
		_step_left = STEP_TIME
		Sound.play("step")


func _leave_ghosts(delta: float) -> void:
	_ghost_left -= delta
	if _ghost_left <= 0.0:
		_ghost_left = GHOST_TIME
		Effects.ghost(get_parent(), _sprite, velocity * delta)
