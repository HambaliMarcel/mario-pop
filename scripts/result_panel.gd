class_name ResultPanel
extends CanvasLayer
## What the player sees at the end of a run, won or lost.

const NO_STAR := Color(0.36, 0.24, 0.15, 0.45)
## The buttons wait this long for the focus, so that a late jump does not press one of them.
const FOCUS_DELAY := 0.5

@onready var _heading: Label = $Panel/Rows/Heading
@onready var _stars: Control = $Panel/Rows/Stars
@onready var _table: Control = $Panel/Rows/Table
@onready var _win_buttons: Control = $Panel/Rows/WinButtons
@onready var _loss_buttons: Control = $Panel/Rows/LossButtons


func _ready() -> void:
	hide()
	var retry := func() -> void: Screens.play_level(Screens.level)
	$Panel/Rows/WinButtons/Next.pressed.connect(_go_on)
	$Panel/Rows/WinButtons/Again.pressed.connect(retry)
	$Panel/Rows/WinButtons/Levels.pressed.connect(Screens.go.bind(Screens.LEVEL_SELECT))
	$Panel/Rows/LossButtons/Retry.pressed.connect(retry)
	$Panel/Rows/LossButtons/Quit.pressed.connect(Screens.go.bind(Screens.TITLE))


func show_loss(reason: String) -> void:
	_heading.text = reason
	_stars.hide()
	_table.hide()
	_win_buttons.hide()
	_appear(_loss_buttons)


## `run` is what Save.record() gets, `improved` what it returns.
func show_win(run: Dictionary, improved: PackedStringArray, map: LevelMap, coins_in_level: int) -> void:
	_heading.text = "Level clear!"
	_loss_buttons.hide()
	_show_value("Time", Menu.time_text(run.time), "time" in improved)
	_show_value("Coins", "%d/%d" % [run.coins, coins_in_level], "coins" in improved)
	_show_value("Gems", "%d/%d" % [run.gems, LevelMap.COUNTS["G"]], "gems" in improved)
	_show_value("Score", str(run.score), "score" in improved)
	if _is_last_level():
		$Panel/Rows/WinButtons/Next.text = "Finish"
	$Panel/Rows/Stars/Fast/Text.text = "Under %s" % Menu.time_text(map.fast).left(-2)
	_appear(_win_buttons)
	_show_star($Panel/Rows/Stars/Finished/Star, run.stars & Save.STAR_FINISHED, 0.35)
	_show_star($Panel/Rows/Stars/Gems/Star, run.stars & Save.STAR_GEMS, 0.6)
	_show_star($Panel/Rows/Stars/Fast/Star, run.stars & Save.STAR_FAST, 0.85)


func _appear(buttons: Control) -> void:
	show()
	Menu.appear($Panel/Rows.get_children())
	create_tween().tween_callback(buttons.get_child(0).grab_focus).set_delay(FOCUS_DELAY)


func _show_value(row: String, value: String, is_best: bool) -> void:
	_table.get_node(row).text = value
	_table.get_node(row + "Best").text = "New best!" if is_best else ""


func _show_star(star: Control, is_earned: int, delay: float) -> void:
	star.modulate = NO_STAR
	if not is_earned:
		return
	star.offset_transform_enabled = true
	var tween := create_tween()
	tween.tween_interval(delay)
	tween.tween_callback(Sound.play.bind("gem", 0.8 + delay * 0.5))
	tween.tween_property(star, "modulate", Color.WHITE, 0.05)
	tween.tween_property(star, "offset_transform_scale", Vector2(1.5, 1.5), 0.08)
	tween.tween_property(star, "offset_transform_scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _is_last_level() -> bool:
	return Screens.level + 1 == LevelMap.files().size()


func _go_on() -> void:
	if _is_last_level():
		Screens.go(Screens.ENDING)
	else:
		Screens.play_level(Screens.level + 1)
