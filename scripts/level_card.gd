class_name LevelCard
extends GameButton
## One level in the level select: a picture, the name and the best results.

const NO_STAR := Color(0.36, 0.24, 0.15, 0.35)

var _sky := Color.WHITE
var _hills: Texture2D
var _tiles: Texture2D

@onready var _picture: Control = $Rows/Picture


func show_level(index: int) -> void:
	var file := LevelMap.files()[index]
	var map := LevelMap.read(file)
	var best: Dictionary = Save.results.get(file, {"time": 0.0, "coins": 0, "gems": 0, "stars": 0})
	_sky = Background.LOOKS[map.ground].sky
	_hills = load("res://assets/game/backgrounds/hills_%s.png" % map.ground)
	_tiles = load("res://assets/game/tiles/%s.png" % map.ground)
	_picture.draw.connect(_draw_picture)
	$Rows/Name.text = "%d  %s" % [index + 1, map.name]
	$Rows/Best/Time.text = Menu.time_text(best.time)
	$Rows/Best/Time.visible = best.time > 0.0
	$Rows/Best/Coins.text = "%d/%d" % [best.coins, map.cells("o").size()]
	for i in 3:
		$Rows/Stars.get_child(i).modulate = Color.WHITE if best.stars >> i & 1 else NO_STAR
	disabled = not Save.is_open(index)
	focus_mode = FOCUS_NONE if disabled else FOCUS_ALL
	$Rows/Picture/Lock.visible = disabled
	pressed.connect(Screens.play_level.bind(index))


## Sky, hills and a strip of ground, in the look of the level.
func _draw_picture() -> void:
	var area := Rect2(Vector2.ZERO, _picture.size)
	_picture.draw_rect(area, _sky)
	_picture.draw_texture_rect_region(_hills, area, Rect2(300, 0, area.size.x * 3.0, area.size.y * 3.0))
	for i in ceili(area.size.x / 64.0):
		_picture.draw_texture_rect_region(_tiles, Rect2(i * 64, area.size.y - 40, 64, 64), Rect2(128, 0, 128, 128))
