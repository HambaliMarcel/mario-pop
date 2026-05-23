extends StaticBody2D

@export_range(1, 40, 1) var tile_count := 3
@export_range(1, 6, 1) var dirt_rows := 2

const TEX_LEFT := preload("res://assets/game/tiles/grassLeft.png")
const TEX_MID := preload("res://assets/game/tiles/grassMid.png")
const TEX_RIGHT := preload("res://assets/game/tiles/grassRight.png")
const TEX_DIRT := preload("res://assets/game/tiles/dirtCenter.png")

var _tile := ViewConfig.TILE_SIZE
var _scale := ViewConfig.ART_SCALE


func _ready() -> void:
	configure(tile_count, dirt_rows)


func configure(tiles: int, dirt: int) -> void:
	tile_count = maxi(1, tiles)
	dirt_rows = maxi(1, dirt)
	_build_collision()
	_build_visuals()


func _build_collision() -> void:
	var width := float(tile_count * _tile)
	var height := float(_tile * dirt_rows)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, height)
	var col := $CollisionShape2D
	col.shape = shape
	col.position = Vector2(width * 0.5, height * 0.5)


func _build_visuals() -> void:
	var visuals: Node2D = $Visuals
	for child in visuals.get_children():
		child.free()

	if tile_count <= 0:
		return

	_paint_grass_row(visuals, 0)
	for row in range(1, dirt_rows):
		_paint_dirt_row(visuals, row)


func _paint_grass_row(parent: Node2D, row: int) -> void:
	var y := float(row * _tile)
	if tile_count == 1:
		_add_sprite(parent, TEX_MID, 0, y)
		return
	_add_sprite(parent, TEX_LEFT, 0, y)
	for i in range(1, tile_count - 1):
		_add_sprite(parent, TEX_MID, i, y)
	_add_sprite(parent, TEX_RIGHT, tile_count - 1, y)


func _paint_dirt_row(parent: Node2D, row: int) -> void:
	var y := float(row * _tile)
	for i in range(tile_count):
		_add_sprite(parent, TEX_DIRT, i, y)


func _add_sprite(parent: Node2D, texture: Texture2D, index: int, y: float) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.position = Vector2(index * _tile, y)
	sprite.scale = Vector2(_scale, _scale)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(sprite)
