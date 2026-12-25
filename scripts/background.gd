class_name Background
extends Node2D
## Sky, two rows of clouds and two rows of hills, each slower than the one in front. Close to the
## bottom of the level it gets dark, so that a pit looks like a pit.

const LOOKS := {
	"grass": {"sky": Color("cdf1f6"), "clouds_far": Color("dcfafc"), "clouds_near": Color("eafdff"), "far": Color("c0eaec"), "deep": Color("21333d")},
	"sand": {"sky": Color("ffdfae"), "clouds_far": Color("ffecd0"), "clouds_near": Color("fff7e6"), "far": Color("f3d3a2"), "deep": Color("5c2a12")},
	"snow": {"sky": Color("a5d0ec"), "clouds_far": Color("bfe0f3"), "clouds_near": Color("dbeffa"), "far": Color.WHITE, "deep": Color("1d3550")},
}
const WIDTH := 2048.0
const DARKNESS := 0.65
const DARK_HEIGHT := 250.0


## The layers have the heights written here when the camera is as low as it can be. When the camera
## rises they sink a little.
func set_look(map: LevelMap) -> void:
	var look: Dictionary = LOOKS[map.ground]
	var level_size := Vector2(map.size) * LevelBuilder.TILE
	var view_top := level_size.y - Level.VIEW_HEIGHT
	RenderingServer.set_default_clear_color(look.sky)
	_add_layer("clouds_far", look.clouds_far, 0.06, Vector2(0, 250), view_top)
	_add_layer("clouds_near", look.clouds_near, 0.12, Vector2(700, 430), view_top)
	_add_layer("far_" + map.ground, look.far, 0.2, Vector2(1100, 480), view_top)
	_add_layer("hills_" + map.ground, Color.WHITE, 0.35, Vector2(0, 640), view_top)
	_add_darkness(level_size, look.deep)


func _add_layer(picture: String, color: Color, speed: float, start: Vector2, view_top: float) -> void:
	var layer := Parallax2D.new()
	layer.scroll_scale = Vector2(speed, speed)
	layer.repeat_size.x = WIDTH
	layer.repeat_times = 3
	layer.scroll_offset = start + Vector2(0, view_top * speed)
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/game/backgrounds/%s.png" % picture)
	sprite.centered = false
	sprite.modulate = color
	layer.add_child(sprite)
	add_child(layer)


func _add_darkness(level_size: Vector2, color: Color) -> void:
	var top := level_size.y - DARK_HEIGHT
	var clear := Color(color, 0.0)
	var dark := Color(color, DARKNESS)
	var darkness := Polygon2D.new()
	darkness.polygon = [Vector2(0, top), Vector2(level_size.x, top), level_size, Vector2(0, level_size.y)]
	darkness.vertex_colors = [clear, clear, dark, dark]
	add_child(darkness)
