extends CanvasLayer
## Changes between screens behind a circle that closes and opens again. Always there.

const TITLE := "res://scenes/title.tscn"
const LEVEL_SELECT := "res://scenes/level_select.tscn"
const LEVEL := "res://scenes/level.tscn"
const ENDING := "res://scenes/ending.tscn"
const CLOSE_TIME := 0.32
## Long enough for the camera of the new screen to get into place.
const DARK_TIME := 0.08
const OPEN_TIME := 0.42

## The level to play, as a place in LevelMap.files().
var level := 0
var is_busy := false
## Whether the last press came from a gamepad. The hints in the levels show the right buttons.
var uses_gamepad := false

@onready var _cover: ColorRect = $Cover


func _ready() -> void:
	_cover.hide()


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		uses_gamepad = false
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion and absf(event.axis_value) > 0.5:
		uses_gamepad = true


func go(scene: String) -> void:
	await cover(_change_scene.bind(scene))


func play_level(index: int) -> void:
	level = index
	await go(LEVEL)


## Closes the circle around `center`, runs `change` in the dark and opens it again.
func cover(change: Callable, center := Vector2(640, 360)) -> void:
	if is_busy:
		return
	is_busy = true
	get_tree().root.gui_disable_input = true
	_cover.show()
	await _move_circle(center, 1.0, 0.0, CLOSE_TIME)
	await change.call()
	await get_tree().create_timer(DARK_TIME).timeout
	await _move_circle(Vector2(640, 360), 0.0, 1.0, OPEN_TIME)
	_cover.hide()
	get_tree().root.gui_disable_input = false
	is_busy = false


func _change_scene(scene: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(scene)
	await get_tree().scene_changed


func _move_circle(center: Vector2, from: float, to: float, time: float) -> void:
	var material: ShaderMaterial = _cover.material
	material.set_shader_parameter("center", center)
	var tween := create_tween()
	tween.tween_method(func(open: float) -> void: material.set_shader_parameter("open", open), from, to, time) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN if to < from else Tween.EASE_OUT)
	await tween.finished
