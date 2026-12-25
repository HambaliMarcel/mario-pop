class_name Hud
extends CanvasLayer
## Hearts, coins and gems on the left, clock and score on the right.

const HEART := preload("res://assets/game/ui/heart.png")
const NO_HEART := preload("res://assets/game/ui/heart_empty.png")
const GEM := preload("res://assets/game/ui/gem.png")
const TITLE_HEIGHT := 120.0
const LOW_TIME := 15
const LOW_TIME_COLOR := Color("ff6b4a")

var _seconds := -1

@onready var _hearts: Array[Node] = $Left/Hearts.get_children()
@onready var _gems: Array[Node] = $Left/Row/Gems.get_children()
@onready var _coins: Label = $Left/Row/Coins
@onready var _star: Control = $Left/Star
@onready var _star_bar: ProgressBar = $Left/Star/Bar
@onready var _time: Label = $Right/Time
@onready var _score: Label = $Right/Score
@onready var _title: Label = $Title


func show_title(number: int, level_name: String) -> void:
	_title.text = "%d  %s" % [number, level_name]
	var place := _title.position.y
	_title.position.y = -TITLE_HEIGHT
	var tween := create_tween().set_trans(Tween.TRANS_BACK)
	tween.tween_property(_title, "position:y", place, 0.5).set_ease(Tween.EASE_OUT).set_delay(0.4)
	tween.tween_property(_title, "position:y", -TITLE_HEIGHT, 0.4).set_ease(Tween.EASE_IN).set_delay(1.7)


func show_hearts(count: int) -> void:
	for i in _hearts.size():
		_hearts[i].texture = HEART if i < count else NO_HEART
	if count < _hearts.size():
		_pop(_hearts[count])


func show_coins(count: int) -> void:
	_coins.text = str(count)
	_pop(_coins)


func show_gems(count: int) -> void:
	_gems[count - 1].texture = GEM
	_pop(_gems[count - 1])


func show_score(score: int) -> void:
	_score.text = str(score)


func show_time(time_left: float) -> void:
	var seconds := ceili(time_left)
	if seconds == _seconds:
		return
	_seconds = seconds
	_time.text = Menu.time_text(seconds).left(-2)
	if seconds <= LOW_TIME:
		_time.add_theme_color_override("font_color", LOW_TIME_COLOR)
		_pop(_time)


## `share` is how much of the star power is left, from 1 to 0.
func show_star_power(share: float) -> void:
	_star.visible = share > 0.0
	_star_bar.value = share


func _pop(part: Control) -> void:
	part.offset_transform_enabled = true
	part.offset_transform_scale = Vector2(1.35, 1.35)
	part.create_tween().tween_property(part, "offset_transform_scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
