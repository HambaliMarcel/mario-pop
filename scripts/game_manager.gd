extends Node

## Global run state: timer, HP, audio, score, win/lose.

signal hp_changed(current: int, maximum: int)
signal time_changed(seconds_left: int)
signal score_changed(score: int, coins: int)
signal star_power_changed(active: bool, seconds_left: float)
signal game_won
signal game_lost(reason: String)

const MAX_HP := 3
const LEVEL_TIME := 90.0
const COIN_VALUE := 10

var hp: int = MAX_HP
var time_left: float = LEVEL_TIME
var state: String = "playing"
var score: int = 0
var coins: int = 0
var checkpoint: Vector2 = Vector2.ZERO
var has_checkpoint: bool = false
var star_power_left: float = 0.0

var _bgm: AudioStreamPlayer
var _sfx: AudioStreamPlayer
var _restart_pending := false

const _SFX := {
	"jump": preload("res://assets/game/audio/sfx_jump.wav"),
	"hurt": preload("res://assets/game/audio/sfx_hurt.wav"),
	"land": preload("res://assets/game/audio/sfx_land.wav"),
	"walk": preload("res://assets/game/audio/sfx_walk.wav"),
	"fall": preload("res://assets/game/audio/sfx_fall.wav"),
	"fail": preload("res://assets/game/audio/sfx_game_over.wav"),
	"retry": preload("res://assets/game/audio/sfx_retry.wav"),
	"coin": preload("res://assets/game/audio/sfx_coin.wav"),
	"win": preload("res://assets/game/audio/sfx_win.ogg"),
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm = AudioStreamPlayer.new()
	var bgm: AudioStream = preload("res://assets/game/audio/bgm_platformer.ogg")
	if bgm is AudioStreamOggVorbis:
		(bgm as AudioStreamOggVorbis).loop = true
	_bgm.stream = bgm
	_bgm.volume_db = -10.0
	add_child(_bgm)
	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)


func start_level() -> void:
	hp = MAX_HP
	time_left = LEVEL_TIME
	state = "playing"
	score = 0
	coins = 0
	checkpoint = Vector2.ZERO
	has_checkpoint = false
	star_power_left = 0.0
	_restart_pending = false
	hp_changed.emit(hp, MAX_HP)
	star_power_changed.emit(false, 0.0)
	time_changed.emit(ceili(time_left))
	score_changed.emit(score, coins)
	if not _bgm.playing:
		_bgm.play()


func add_score(amount: int) -> void:
	if state != "playing":
		return
	score = maxi(0, score + amount)
	score_changed.emit(score, coins)


func collect_coin() -> void:
	if state != "playing":
		return
	coins += 1
	score += COIN_VALUE
	score_changed.emit(score, coins)
	play_sfx("coin")


func set_checkpoint(pos: Vector2) -> void:
	checkpoint = pos
	has_checkpoint = true


func activate_star_power(duration: float) -> void:
	if state != "playing":
		return
	star_power_left = maxf(star_power_left, duration)
	star_power_changed.emit(true, star_power_left)


func is_star_power_active() -> bool:
	return star_power_left > 0.0


func _process(delta: float) -> void:
	if star_power_left > 0.0:
		star_power_left = maxf(0.0, star_power_left - delta)
		star_power_changed.emit(star_power_left > 0.0, star_power_left)
	if state != "playing":
		return
	time_left -= delta
	time_changed.emit(maxi(0, ceili(time_left)))
	if time_left <= 0.0:
		lose("Time's up!")


func take_damage(_amount: int = 1) -> void:
	if state != "playing" or is_star_power_active():
		return
	hp = maxi(0, hp - 1)
	hp_changed.emit(hp, MAX_HP)
	play_sfx("hurt")
	if hp <= 0:
		lose("You ran out of HP!")


func win() -> void:
	if state != "playing":
		return
	var bonus := ceili(time_left) * 5
	if bonus > 0:
		add_score(bonus)
	state = "won"
	play_sfx("win")
	game_won.emit()


func lose(reason: String) -> void:
	if state == "lost" or state == "won":
		return
	state = "lost"
	play_sfx("fail")
	game_lost.emit(reason)


func lose_pit(reason: String) -> void:
	if state != "playing":
		return
	lose(reason)
	_schedule_auto_restart(1.6)


func _schedule_auto_restart(delay_sec: float) -> void:
	if _restart_pending:
		return
	_restart_pending = true
	await get_tree().create_timer(delay_sec).timeout
	if state != "lost":
		_restart_pending = false
		return
	play_sfx("retry")
	await get_tree().create_timer(0.35).timeout
	get_tree().reload_current_scene()


func play_sfx(sfx_name: String) -> void:
	if not _SFX.has(sfx_name):
		return
	_sfx.stream = _SFX[sfx_name]
	_sfx.play()
