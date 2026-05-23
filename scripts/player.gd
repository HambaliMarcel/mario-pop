extends CharacterBody2D

const WALK_SPEED := 240.0
const STAR_SPEED_MULT := 1.35
const JUMP_VELOCITY := -430.0
const GRAVITY := 980.0
const MAX_JUMPS := 2
const COYOTE_TIME := 0.12
const JUMP_BUFFER := 0.1
const INVINCIBLE_TIME := 1.0
const STEP_INTERVAL := 0.34
const DASH_SPEED := 520.0
const DASH_DURATION := 0.16
const DASH_COOLDOWN := 0.75

var _coyote_left := 0.0
var _jump_buffer_left := 0.0
var _jumps_left := MAX_JUMPS
var _won := false
var _was_on_floor := false
var _invincible_left := 0.0
var _step_timer := 0.0
var _pit_triggered := false
var _left_ground := false
var _dash_left := 0.0
var _dash_cooldown_left := 0.0
var _dash_direction := 0.0
var _star_pulse := 0.0

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _collision: CollisionShape2D = $CollisionShape2D
@onready var _camera: Camera2D = $Camera2D


func _ready() -> void:
	add_to_group("player")
	var shape := RectangleShape2D.new()
	shape.size = Vector2(34.0, 52.0)
	_collision.shape = shape
	_collision.position = Vector2(0.0, -26.0)
	_sprite.centered = true
	_sprite.scale = Vector2(ViewConfig.PLAYER_SPRITE_SCALE, ViewConfig.PLAYER_SPRITE_SCALE)
	_sprite.position = Vector2(0.0, -64.0)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.play("idle")
	_configure_camera()
	call_deferred("_snap_camera")


func _configure_camera() -> void:
	_camera.make_current()
	_camera.top_level = true
	_camera.reset_smoothing()
	_camera.offset = Vector2.ZERO
	_camera.position_smoothing_enabled = true
	_camera.position_smoothing_speed = 14.0
	_camera.limit_left = 0
	_camera.limit_top = 0
	_camera.limit_bottom = ViewConfig.GROUND_BOTTOM_Y + int(ViewConfig.CAMERA_BOTTOM_PAD)
	_camera.limit_smoothed = true
	_camera.drag_horizontal_enabled = false
	_camera.drag_vertical_enabled = false
	_update_camera(true)


func _snap_camera() -> void:
	_update_camera(true)


func set_level_limit(right: int) -> void:
	_camera.limit_right = right


func _update_camera(instant: bool = false) -> void:
	var cam_x := roundf(global_position.x)
	var cam_y := roundf(ViewConfig.CAMERA_ANCHOR_Y)
	var target := Vector2(cam_x, cam_y)
	if instant:
		_camera.global_position = target
		_camera.reset_smoothing()
	else:
		_camera.global_position = _camera.global_position.lerp(
			target,
			1.0 - exp(-14.0 * get_physics_process_delta_time())
		)
	_camera.force_update_scroll()


func freeze_for_win() -> void:
	_won = true
	velocity = Vector2.ZERO
	_sprite.play("idle")


func respawn_at_checkpoint() -> void:
	_pit_triggered = false
	_left_ground = false
	_jumps_left = MAX_JUMPS
	velocity = Vector2.ZERO
	global_position = GameManager.checkpoint
	_invincible_left = INVINCIBLE_TIME * 1.5
	_sprite.modulate = Color(0.7, 1.0, 1.0)
	set_physics_process(true)
	GameManager.play_sfx("retry")
	_update_camera(true)


func die_in_gap() -> void:
	if _pit_triggered or _won or GameManager.state != "playing":
		return
	_pit_triggered = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	GameManager.play_sfx("fall")
	GameManager.lose_pit("Fell into a pit!")


func receive_damage(_amount: int) -> void:
	if _won or _invincible_left > 0.0 or GameManager.state != "playing":
		return
	if GameManager.is_star_power_active():
		return
	GameManager.take_damage(1)
	_invincible_left = INVINCIBLE_TIME
	_sprite.modulate = Color(1.0, 0.45, 0.45)


func _physics_process(delta: float) -> void:
	if _won or GameManager.state != "playing":
		if GameManager.state != "playing":
			velocity = Vector2.ZERO
		return

	_invincible_left = maxf(0.0, _invincible_left - delta)
	_dash_left = maxf(0.0, _dash_left - delta)
	_dash_cooldown_left = maxf(0.0, _dash_cooldown_left - delta)
	_star_pulse += delta * 8.0
	if _invincible_left <= 0.0 and not GameManager.is_star_power_active():
		_sprite.modulate = Color.WHITE
	elif GameManager.is_star_power_active():
		var pulse := 0.85 + sin(_star_pulse) * 0.15
		_sprite.modulate = Color(1.0, pulse, 0.45)

	var on_floor := is_on_floor()
	if on_floor:
		_left_ground = false
		_jumps_left = MAX_JUMPS
	elif _was_on_floor:
		_left_ground = true

	if not on_floor:
		velocity.y += GRAVITY * delta
		_coyote_left = maxf(_coyote_left - delta, 0.0)
	else:
		_coyote_left = COYOTE_TIME

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_left = JUMP_BUFFER
	else:
		_jump_buffer_left = maxf(_jump_buffer_left - delta, 0.0)

	if _jump_buffer_left > 0.0 and _jumps_left > 0:
		var can_ground_jump := _coyote_left > 0.0
		var can_air_jump := not on_floor and _coyote_left <= 0.0
		if can_ground_jump or can_air_jump:
			velocity.y = JUMP_VELOCITY
			_jumps_left -= 1
			_jump_buffer_left = 0.0
			_coyote_left = 0.0
			GameManager.play_sfx("jump")

	var direction := Input.get_axis("move_left", "move_right")
	if _dash_left > 0.0:
		velocity.x = _dash_direction * DASH_SPEED
	elif direction != 0.0:
		var speed := WALK_SPEED
		if GameManager.is_star_power_active():
			speed *= STAR_SPEED_MULT
		velocity.x = direction * speed
		_sprite.flip_h = direction < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * delta * 10.0)

	if Input.is_action_just_pressed("dash") and _dash_cooldown_left <= 0.0 and _dash_left <= 0.0:
		var dash_dir := direction
		if absf(dash_dir) < 0.05:
			dash_dir = -1.0 if _sprite.flip_h else 1.0
		_dash_direction = dash_dir
		_dash_left = DASH_DURATION
		_dash_cooldown_left = DASH_COOLDOWN
		GameManager.play_sfx("walk")

	move_and_slide()
	_update_camera()
	_check_pit_fall()
	_update_footsteps(delta, direction)
	if is_on_floor() and not _was_on_floor and velocity.y >= 0.0:
		GameManager.play_sfx("land")
	_was_on_floor = is_on_floor()
	_update_animation(direction)


func _check_pit_fall() -> void:
	if _pit_triggered or _won or GameManager.state != "playing":
		return
	if not _left_ground:
		return
	if global_position.y <= ViewConfig.PIT_DEATH_Y:
		return
	if is_on_floor():
		return
	_trigger_pit_death()


func _trigger_pit_death() -> void:
	_pit_triggered = true
	velocity = Vector2.ZERO
	GameManager.play_sfx("fall")
	if GameManager.has_checkpoint:
		await get_tree().create_timer(0.45).timeout
		respawn_at_checkpoint()
		return
	set_physics_process(false)
	GameManager.lose_pit("Fell into a pit!")


func _update_footsteps(delta: float, direction: float) -> void:
	if not is_on_floor() or absf(direction) <= 0.05:
		_step_timer = 0.0
		return
	_step_timer -= delta
	if _step_timer <= 0.0:
		GameManager.play_sfx("walk")
		_step_timer = STEP_INTERVAL


func _update_animation(direction: float) -> void:
	if not is_on_floor():
		_sprite.play("jump")
	elif absf(direction) > 0.05:
		_sprite.play("walk")
	else:
		_sprite.play("idle")
