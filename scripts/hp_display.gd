extends HBoxContainer

const BAR_FILL := Color(0.22, 0.86, 0.38, 1.0)
const BAR_EMPTY := Color(0.28, 0.28, 0.32, 1.0)

@onready var _bars: Array[ColorRect] = [
	$Bar1,
	$Bar2,
	$Bar3,
]


func set_hp(current: int, maximum: int) -> void:
	for i in range(_bars.size()):
		_bars[i].visible = i < maximum
		_bars[i].color = BAR_FILL if i < current else BAR_EMPTY
