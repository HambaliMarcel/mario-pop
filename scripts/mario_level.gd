extends Node2D

@onready var _player: CharacterBody2D = $World/Player
@onready var _goal: Area2D = $World/GoalFlag
@onready var _level_root: Node2D = $World/LevelRoot
@onready var _win_label: Label = $HUD/WinLabel
@onready var _lose_label: Label = $HUD/LoseLabel
@onready var _timer_label: Label = $HUD/TimerLabel
@onready var _hp_display: HBoxContainer = $HUD/HpBars

var _score_label: Label = null
var _checkpoint_label: Label = null


func _ready() -> void:
	_ensure_score_label()
	_ensure_checkpoint_label()
	LevelBuilder.build(_level_root, _goal)
	if _player.has_method("set_level_limit"):
		_player.set_level_limit(LevelBuilder.LEVEL_WIDTH)
	_goal.player_reached_goal.connect(_on_player_reached_goal)
	GameManager.start_level()
	GameManager.hp_changed.connect(_on_hp_changed)
	GameManager.time_changed.connect(_on_time_changed)
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.game_won.connect(_on_game_won)
	GameManager.game_lost.connect(_on_game_lost)
	_on_hp_changed(GameManager.hp, GameManager.MAX_HP)
	_on_time_changed(int(GameManager.time_left))
	_on_score_changed(GameManager.score, GameManager.coins)


func _ensure_score_label() -> void:
	var hud := get_node_or_null("HUD")
	if hud == null:
		return
	_score_label = hud.get_node_or_null("ScoreLabel") as Label
	if _score_label != null:
		return
	_score_label = Label.new()
	_score_label.name = "ScoreLabel"
	_score_label.text = "Coins: 0   Score: 0"
	_score_label.position = Vector2(ViewConfig.WIDTH - 280.0, 16.0)
	_score_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45))
	_score_label.add_theme_font_size_override("font_size", 22)
	hud.add_child(_score_label)


func _ensure_checkpoint_label() -> void:
	var hud := get_node_or_null("HUD")
	if hud == null:
		return
	_checkpoint_label = hud.get_node_or_null("CheckpointLabel") as Label
	if _checkpoint_label != null:
		return
	_checkpoint_label = Label.new()
	_checkpoint_label.name = "CheckpointLabel"
	_checkpoint_label.text = "Checkpoint: —"
	_checkpoint_label.position = Vector2(ViewConfig.WIDTH - 280.0, 44.0)
	_checkpoint_label.add_theme_color_override("font_color", Color(0.65, 0.85, 1.0))
	_checkpoint_label.add_theme_font_size_override("font_size", 16)
	hud.add_child(_checkpoint_label)


func _process(_delta: float) -> void:
	if _checkpoint_label == null:
		return
	_checkpoint_label.text = "Checkpoint: %s" % ("saved" if GameManager.has_checkpoint else "—")


func _on_player_reached_goal() -> void:
	if _player.has_method("freeze_for_win"):
		_player.freeze_for_win()
	GameManager.win()


func _on_game_won() -> void:
	var bonus := ceili(GameManager.time_left) * 5
	_win_label.text = "YOU WIN!\nCoins: %d  Score: %d\nTime bonus: +%d\nPress R to restart." % [
		GameManager.coins, GameManager.score, bonus
	]
	_win_label.visible = true


func _on_game_lost(reason: String) -> void:
	_lose_label.text = "%s\nPress R to retry." % reason
	_lose_label.visible = true


func _on_hp_changed(current: int, maximum: int) -> void:
	if _hp_display.has_method("set_hp"):
		_hp_display.set_hp(current, maximum)


func _on_time_changed(seconds_left: int) -> void:
	_timer_label.text = "Time: %02d:%02d" % [seconds_left / 60, seconds_left % 60]
	if seconds_left <= 10:
		_timer_label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
	else:
		_timer_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))


func _on_score_changed(score: int, coins: int) -> void:
	if _score_label == null:
		return
	_score_label.text = "Coins: %d   Score: %d" % [coins, score]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_R):
		GameManager.play_sfx("retry")
		get_tree().reload_current_scene()
