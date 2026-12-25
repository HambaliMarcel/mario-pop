class_name Hint
extends Node2D
## Shows what to press, for the keyboard or for the gamepad, whichever was used last.

const DARK := Color("4a3524")
const LIGHT := Color("fff6e0")
const PRESSED := Color("ffcc00")
const PAD_BUTTONS: PackedVector2Array = [Vector2(0, 30), Vector2(30, 0), Vector2(-30, 0), Vector2(0, -30)]
const HINTS := {
	1: {"word": "Run", "keys": ["A", "D"], "pad": -1},
	2: {"word": "Jump", "keys": ["Space"], "pad": 0},
	3: {"word": "Jump twice", "keys": ["Space", "Space"], "pad": 0},
	4: {"word": "Stomp!", "keys": []},
	5: {"word": "Dash", "keys": ["Shift"], "pad": 2},
}

## A key of HINTS.
var kind := 1

@onready var _keys: Control = $Sign/Keys
@onready var _pad: Control = $Sign/Pad


func _ready() -> void:
	$Sign/Word.text = HINTS[kind].word
	for i in _keys.get_child_count():
		var key: Label = _keys.get_child(i)
		key.visible = i < HINTS[kind].keys.size()
		if key.visible:
			key.text = HINTS[kind].keys[i]
	_pad.draw.connect(_draw_pad)


func _process(_delta: float) -> void:
	var has_button: bool = HINTS[kind].has("pad")
	_keys.visible = has_button and not Screens.uses_gamepad
	_pad.visible = has_button and Screens.uses_gamepad


## The stick for running, otherwise the four buttons with the right one lit.
func _draw_pad() -> void:
	var middle := _pad.size / 2.0
	if HINTS[kind].pad < 0:
		_pad.draw_circle(middle, 46.0, DARK, true, -1.0, true)
		_pad.draw_circle(middle + Vector2(16, 0), 28.0, PRESSED, true, -1.0, true)
		return
	for i in PAD_BUTTONS.size():
		_pad.draw_circle(middle + PAD_BUTTONS[i], 21.0, DARK, true, -1.0, true)
		_pad.draw_circle(middle + PAD_BUTTONS[i], 16.0, PRESSED if i == HINTS[kind].pad else LIGHT, true, -1.0, true)
