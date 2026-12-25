class_name Level
extends Node2D
## One run of a level: builds it, keeps hearts, clock, coins and score, and decides how it ends.

const MAX_HEARTS := 3
const POINTS := {"coin": 10, "gem": 200, "star": 50}
const STOMP_POINTS := 100
const SECOND_POINTS := 5
## Below this much under the surface of water or lava there is no way back.
const DROWN_DEPTH := 40.0
const VIEW_HEIGHT := 1440.0

## The level's text, read from its file unless it was set before.
var map: LevelMap
var hearts := MAX_HEARTS
var coins := 0
var gems := 0
var score := 0
var time_left := 0.0
## False before the start, while the player is brought back after a fall, and at the end.
var is_running := false

var _file := ""
var _coins_in_level := 0
var _size := Vector2.ZERO
var _come_back := Vector2.ZERO

@onready var player: Player = $Player
@onready var _world: Node2D = $World
@onready var _camera: LevelCamera = $Camera
@onready var _hud: Hud = $Hud
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _result: ResultPanel = $ResultPanel


func _ready() -> void:
	_file = LevelMap.files()[Screens.level]
	if not map:
		map = LevelMap.read(_file)
	for error in map.errors:
		push_error(error)
	LevelBuilder.build(map, _world)
	_listen_to_things()
	_size = Vector2(map.size) * LevelBuilder.TILE
	$Walls/Right.position.x = _size.x
	$Background.set_look(map)
	_come_back = LevelBuilder.feet(map.cells("P")[0])
	player.place(_come_back)
	player.was_hurt.connect(_on_player_hurt)
	_camera.set_level_size(_size)
	_camera.jump_to(player)
	time_left = map.time
	_coins_in_level = map.cells("o").size()
	_hud.show_title(Screens.level + 1, map.name)
	Sound.start_music()
	is_running = true


func _physics_process(delta: float) -> void:
	_camera.follow(player, delta)
	if not is_running:
		return
	time_left = maxf(time_left - delta, 0.0)
	_hud.show_time(time_left)
	_hud.show_star_power(player.star_left / Player.STAR_TIME)
	if time_left == 0.0:
		_lose("Time's up!")
	elif _has_fallen():
		_fall()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and is_running and not Screens.is_busy:
		get_viewport().set_input_as_handled()
		_pause_menu.open()


func _listen_to_things() -> void:
	for thing in _world.get_children():
		if thing is Pickup:
			thing.taken.connect(_on_pickup_taken.bind(thing))
		elif thing is Enemy:
			thing.defeated.connect(_on_enemy_defeated.bind(thing))
		elif thing is Checkpoint:
			thing.reached.connect(_on_checkpoint_reached.bind(thing))
		elif thing is Goal:
			thing.reached.connect(_win)


func _on_pickup_taken(pickup: Pickup) -> void:
	_add_points(POINTS[pickup.kind])
	match pickup.kind:
		"coin":
			coins += 1
			_hud.show_coins(coins)
		"gem":
			gems += 1
			_hud.show_gems(gems)
			Effects.text(_world, pickup.position, "+%d" % POINTS.gem)
		"star":
			player.start_star_power()


func _on_enemy_defeated(enemy: Enemy) -> void:
	_add_points(STOMP_POINTS)
	Effects.text(_world, enemy.position - Vector2(0, 60), "+%d" % STOMP_POINTS)
	Effects.dust(_world, enemy.position, 8)
	_camera.shake(7.0)
	_hold_still(0.05)


func _on_checkpoint_reached(checkpoint: Checkpoint) -> void:
	_come_back = checkpoint.position


func _on_player_hurt() -> void:
	Sound.play("hurt")
	_camera.shake(16.0)
	_hold_still(0.09)
	_lose_heart()


func _lose_heart() -> void:
	hearts -= 1
	_hud.show_hearts(hearts)
	if hearts == 0:
		_lose("Out of hearts!")


func _has_fallen() -> bool:
	var chest := Vector2i(((player.position - Vector2(0, DROWN_DEPTH)) / LevelBuilder.TILE).floor())
	return map.at(chest) == "~" or player.position.y > _size.y + LevelBuilder.TILE


func _fall() -> void:
	is_running = false
	player.is_frozen = true
	player.hide()
	Sound.play("fall")
	Effects.dust(_world, player.position - Vector2(0, 90), 14)
	_lose_heart()
	if hearts == 0:
		return
	await get_tree().create_timer(0.4).timeout
	await Screens.cover(_bring_back, player.get_global_transform_with_canvas().origin.clamp(Vector2.ZERO, Vector2(1280, 720)))
	is_running = true


func _bring_back() -> void:
	player.place(_come_back)
	player.protect()
	player.is_frozen = false
	player.show()
	_camera.jump_to(player)


func _win() -> void:
	if not is_running:
		return
	is_running = false
	player.is_cheering = true
	_add_points(int(time_left) * SECOND_POINTS)
	Sound.stop_music()
	Sound.play("win")
	var time := map.time - time_left
	var stars := Save.STAR_FINISHED
	if gems == LevelMap.COUNTS["G"]:
		stars |= Save.STAR_GEMS
	if time <= map.fast:
		stars |= Save.STAR_FAST
	var run := {"time": time, "coins": coins, "gems": gems, "score": score, "stars": stars}
	var improved := Save.record(_file, run)
	await get_tree().create_timer(1.1).timeout
	_result.show_win(run, improved, map, _coins_in_level)


func _lose(reason: String) -> void:
	is_running = false
	player.drop_out()
	Sound.stop_music()
	Sound.play("game_over")
	await get_tree().create_timer(1.0).timeout
	_result.show_loss(reason)


func _add_points(points: int) -> void:
	score += points
	_hud.show_score(score)


## A very short stop that gives hits their weight.
func _hold_still(seconds: float) -> void:
	Engine.time_scale = 0.05
	get_tree().create_timer(seconds, true, false, true).timeout.connect(Engine.set_time_scale.bind(1.0))
