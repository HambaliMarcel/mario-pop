class_name LevelCamera
extends Camera2D
## Glides after the player, looks a little ahead and stays inside the level.

const LOOK_AHEAD := 300.0
const HEIGHT := 230.0
## The view stays level during a jump of this height.
const JUMP_ROOM := 460.0
const SMOOTHING := 6.0
const SHAKE_FADE := 90.0
const HALF_VIEW := Vector2(1280, 720)

var _floor_y := 0.0
var _shake := 0.0
var _last_place := Vector2.ZERO


func _physics_process(delta: float) -> void:
	_shake = move_toward(_shake, 0.0, SHAKE_FADE * delta)
	offset = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake))


func set_level_size(level_size: Vector2) -> void:
	_last_place = level_size - HALF_VIEW


func follow(player: Player, delta: float) -> void:
	position = position.lerp(_place_for(player), 1.0 - exp(-SMOOTHING * delta))


## Goes to the player at once, for the start and after a fall.
func jump_to(player: Player) -> void:
	_floor_y = player.position.y
	position = _place_for(player)
	reset_physics_interpolation()


func shake(strength: float) -> void:
	_shake = strength


func _place_for(player: Player) -> Vector2:
	if player.is_on_floor():
		_floor_y = player.position.y
	var y := clampf(_floor_y, player.position.y, player.position.y + JUMP_ROOM)
	var place := Vector2(player.position.x + player.facing * LOOK_AHEAD, y - HEIGHT)
	return place.clamp(HALF_VIEW, _last_place)
