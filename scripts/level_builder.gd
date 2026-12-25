class_name LevelBuilder
extends RefCounted
## Turns a LevelMap into nodes: one TileMapLayer for ground, water and scenery, and a scene for
## everything that moves or can be touched. Scenes have their origin at the middle of their feet.

const TILE := 128
## How far an enemy goes to each side, in tiles.
const PATROL_REACH := 4

const THINGS := {
	"o": preload("res://scenes/coin.tscn"),
	"G": preload("res://scenes/gem.tscn"),
	"*": preload("res://scenes/star.tscn"),
	"C": preload("res://scenes/checkpoint.tscn"),
	"F": preload("res://scenes/goal.tscn"),
	"S": preload("res://scenes/spring.tscn"),
	"^": preload("res://scenes/spikes.tscn"),
	"%": preload("res://scenes/falling_logs.tscn"),
	"b": preload("res://scenes/bee.tscn"),
	"s": preload("res://scenes/slime.tscn"),
	"w": preload("res://scenes/saw.tscn"),
}
const HINT := preload("res://scenes/hint.tscn")
const PLATFORM := preload("res://scenes/moving_platform.tscn")

# Places in the tile sheets; all three sheets share one layout. The first two rows hold the 16
# ground tiles, one for every set of open sides: 1 top, 2 right, 4 bottom, 8 left.
const SIDES := {1: Vector2i.UP, 2: Vector2i.RIGHT, 4: Vector2i.DOWN, 8: Vector2i.LEFT}
const SLOPES := {"/": Vector2i(0, 2), "\\": Vector2i(1, 2)}
const UNDER_SLOPES := {"/": Vector2i(2, 2), "\\": Vector2i(3, 2)}
const THIN_SINGLE := Vector2i(4, 2)
const THIN_LEFT_END := Vector2i(5, 2)
const THIN_MIDDLE := Vector2i(6, 2)
const THIN_RIGHT_END := Vector2i(7, 2)
const CRATE := Vector2i(0, 3)
const SCENERY := {
	",": Vector2i(1, 3), ";": Vector2i(2, 3), ":": Vector2i(3, 3), "f": Vector2i(4, 3),
	">": Vector2i(5, 3), "e": Vector2i(6, 3),
}
const TALL := {"T": Vector2i(0, 6), "t": Vector2i(1, 6)}
const LIQUID_TOP := Vector2i(0, 4)
const LIQUID := Vector2i(0, 5)
const LIQUID_FRAMES := 8

const HALF := TILE / 2.0
const BLOCK: PackedVector2Array = [Vector2(-HALF, -HALF), Vector2(HALF, -HALF), Vector2(HALF, HALF), Vector2(-HALF, HALF)]
const THIN_BLOCK: PackedVector2Array = [Vector2(-HALF, -HALF), Vector2(HALF, -HALF), Vector2(HALF, -20), Vector2(-HALF, -20)]
const SLOPE_UP: PackedVector2Array = [Vector2(HALF, -HALF), Vector2(HALF, HALF), Vector2(-HALF, HALF)]
const SLOPE_DOWN: PackedVector2Array = [Vector2(-HALF, -HALF), Vector2(HALF, HALF), Vector2(-HALF, HALF)]


static func build(map: LevelMap, world: Node2D) -> void:
	var tiles := TileMapLayer.new()
	tiles.tile_set = _make_tile_set(map.ground)
	world.add_child(tiles)
	for y in map.size.y:
		for x in map.size.x:
			_build_cell(map, Vector2i(x, y), tiles, world)
	_build_frame(map, tiles)
	for run in map.runs("-", Vector2i.RIGHT):
		var middle: Vector2 = Vector2(run[0]) + Vector2(LevelMap.PLATFORM_WIDTH / 2.0, 0.0)
		_add_platform(world, middle * TILE, Vector2(run[1] - LevelMap.PLATFORM_WIDTH, 0) * TILE)
	for run in map.runs("|", Vector2i.DOWN):
		_add_platform(world, (Vector2(run[0]) + Vector2(0.5, 0.0)) * TILE, Vector2(0, run[1] - 1) * TILE)


## Where something stands that is written in this cell.
static func feet(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 1.0)) * TILE


static func _build_cell(map: LevelMap, cell: Vector2i, tiles: TileMapLayer, world: Node2D) -> void:
	var tile := map.at(cell)
	if tile == "#":
		tiles.set_cell(cell, 0, _ground_tile(map, cell))
	elif tile == "=":
		tiles.set_cell(cell, 0, _thin_tile(map, cell))
	elif tile == "X":
		tiles.set_cell(cell, 0, CRATE)
	elif tile == "~":
		tiles.set_cell(cell, 0, LIQUID if map.at(cell + Vector2i.UP) == "~" else LIQUID_TOP)
	elif SLOPES.has(tile):
		tiles.set_cell(cell, 0, SLOPES[tile])
	elif SCENERY.has(tile):
		tiles.set_cell(cell, 0, SCENERY[tile])
	elif TALL.has(tile):
		tiles.set_cell(cell, 0, TALL[tile])
	elif THINGS.has(tile):
		var thing: Node2D = THINGS[tile].instantiate()
		thing.position = feet(cell)
		if thing is Enemy:
			_set_patrol(map, cell, thing)
		world.add_child(thing)
	elif tile.is_valid_int():
		var hint: Hint = HINT.instantiate()
		hint.kind = tile.to_int()
		hint.position = feet(cell)
		world.add_child(hint)


## Repeats the ground and the water at the edges, for the moments when the camera shakes.
static func _build_frame(map: LevelMap, tiles: TileMapLayer) -> void:
	for y in map.size.y + 1:
		for x in range(-1, map.size.x + 1):
			var edge := Vector2i(x, y).clamp(Vector2i.ZERO, map.size - Vector2i.ONE)
			if edge != Vector2i(x, y) and "#~".contains(map.at(edge)):
				tiles.set_cell(Vector2i(x, y), 0, tiles.get_cell_atlas_coords(edge))


static func _ground_tile(map: LevelMap, cell: Vector2i) -> Vector2i:
	var above := map.at(cell + Vector2i.UP)
	if UNDER_SLOPES.has(above):
		return UNDER_SLOPES[above]
	var open := 0
	for side: int in SIDES:
		if not _is_ground(map, cell + SIDES[side]):
			open += side
	return Vector2i(open % 8, open >> 3)


## The ground goes on past the left, right and lower edge of the map.
static func _is_ground(map: LevelMap, cell: Vector2i) -> bool:
	return cell.x < 0 or cell.x >= map.size.x or cell.y >= map.size.y or "#/\\".contains(map.at(cell))


static func _thin_tile(map: LevelMap, cell: Vector2i) -> Vector2i:
	var joins_left := "=#X".contains(map.at(cell + Vector2i.LEFT))
	var joins_right := "=#X".contains(map.at(cell + Vector2i.RIGHT))
	if joins_left and joins_right:
		return THIN_MIDDLE
	if joins_right:
		return THIN_LEFT_END
	return THIN_RIGHT_END if joins_left else THIN_SINGLE


static func _set_patrol(map: LevelMap, cell: Vector2i, enemy: Enemy) -> void:
	enemy.left = feet(cell).x - _patrol_length(map, cell, Vector2i.LEFT, enemy.flies) * TILE
	enemy.right = feet(cell).x + _patrol_length(map, cell, Vector2i.RIGHT, enemy.flies) * TILE


static func _patrol_length(map: LevelMap, cell: Vector2i, step: Vector2i, flies: bool) -> int:
	var length := 0
	while length < PATROL_REACH and _can_patrol(map, cell + step * (length + 1), flies):
		length += 1
	return length


## Everybody turns at walls, walkers also at ledges, spikes, springs and places where the player
## starts.
static func _can_patrol(map: LevelMap, cell: Vector2i, flies: bool) -> bool:
	if cell.x < 0 or cell.x >= map.size.x or "#X/\\=".contains(map.at(cell)):
		return false
	return flies or ("#X=".contains(map.at(cell + Vector2i.DOWN)) and not "^SPC".contains(map.at(cell)))


static func _add_platform(world: Node2D, start: Vector2, travel: Vector2) -> void:
	var platform: MovingPlatform = PLATFORM.instantiate()
	platform.position = start
	platform.travel = travel
	world.add_child(platform)


static func _make_tile_set(ground: String) -> TileSet:
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(TILE, TILE)
	tile_set.add_physics_layer()
	var sheet := TileSetAtlasSource.new()
	sheet.texture = load("res://assets/game/tiles/%s.png" % ground)
	sheet.texture_region_size = tile_set.tile_size
	tile_set.add_source(sheet)
	for i in 16:
		_add_tile(sheet, Vector2i(i % 8, i >> 3), BLOCK)
	_add_tile(sheet, SLOPES["/"], SLOPE_UP)
	_add_tile(sheet, SLOPES["\\"], SLOPE_DOWN)
	_add_tile(sheet, UNDER_SLOPES["/"], BLOCK)
	_add_tile(sheet, UNDER_SLOPES["\\"], BLOCK)
	_add_tile(sheet, CRATE, BLOCK)
	for place: Vector2i in [THIN_SINGLE, THIN_LEFT_END, THIN_MIDDLE, THIN_RIGHT_END]:
		_add_tile(sheet, place, THIN_BLOCK).set_collision_polygon_one_way(0, 0, true)
	for place: Vector2i in SCENERY.values():
		_add_tile(sheet, place)
	for place: Vector2i in TALL.values():
		_add_tile(sheet, place, [], Vector2i(1, 3)).texture_origin.y = TILE
	for place: Vector2i in [LIQUID_TOP, LIQUID]:
		_add_tile(sheet, place).z_index = 1
		sheet.set_tile_animation_frames_count(place, LIQUID_FRAMES)
		sheet.set_tile_animation_speed(place, 6.0)
	return tile_set


static func _add_tile(sheet: TileSetAtlasSource, place: Vector2i, solid: PackedVector2Array = [], cells := Vector2i.ONE) -> TileData:
	sheet.create_tile(place, cells)
	var data := sheet.get_tile_data(place, 0)
	if solid:
		data.add_collision_polygon(0)
		data.set_collision_polygon_points(0, 0, solid)
	return data
