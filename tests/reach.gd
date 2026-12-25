extends RefCounted
## Finds out which cells of a level the player can get to. From every cell that it can stand on it
## tries a set of jumps and falls, computed with the constants of the player. Enemies are left out.

const SPRING_SPEED: float = preload("res://scripts/spring.gd").SPEED
const TILE := 128.0
const DELTA := 1.0 / 60.0
const HALF_WIDTH := 34.0
const HEIGHT := 124.0
const MAX_TICKS := 150
const NEVER := -1
const NOWHERE := Vector2i(-1, -1)
## How far one leap can lead, in tiles.
const FAR := 10
const HIGH := 7

enum { NOTHING, THING, SPIKES, SPRING, LIQUID }


## One way to leave a cell: launch speed, tick at which the jump button is let go, ticks of the air
## jump and of the dash, and the number of tiles after which the player stops steering.
class Leap:
	var speed: float
	var let_go: int
	var air_jump: int
	var dash: int
	var tiles: int

	func _init(new_speed: float, new_let_go: int, new_air_jump: int, new_dash: int, new_tiles: int) -> void:
		speed = new_speed
		let_go = new_let_go
		air_jump = new_air_jump
		dash = new_dash
		tiles = new_tiles


var map: LevelMap
## How much of its speed the player uses. Below 1 every jump keeps some room for mistakes.
var effort := 0.95
## The cells that the player can stand on and get to.
var reached := {}
## The coins, gems, stars and flags that the player can touch.
var touched := {}
## The reached cells from which there is no way to the flag.
var dead_ends: Array[Vector2i] = []

var _width := 0
var _solid := PackedByteArray()
var _floor := PackedByteArray()
var _moving := PackedByteArray()
var _special := PackedByteArray()
var _things: Array[Vector2i] = []
var _standable: Array[Vector2i] = []
var _known_landings := {}


func _init(level_map: LevelMap) -> void:
	map = level_map
	_width = map.size.x
	var count := _width * map.size.y
	_solid.resize(count)
	_floor.resize(count)
	_moving.resize(count)
	_special.resize(count)
	for y in map.size.y:
		for x in _width:
			_read_cell(Vector2i(x, y), y * _width + x)
	for y in range(-1, map.size.y):
		for x in _width:
			if can_stand(Vector2i(x, y)):
				_standable.append(Vector2i(x, y))


func can_stand(cell: Vector2i) -> bool:
	if not _is_floor(cell.x, cell.y + 1) or _is_solid(cell.x, cell.y):
		return false
	return cell.y < 0 or _special[cell.y * _width + cell.x] not in [SPIKES, LIQUID]


## Fills `reached`, `touched` and `dead_ends`, beginning at the start of the level.
func search() -> void:
	var start := map.cells("P")[0]
	var open: Array[Vector2i] = [start]
	var visited: Array[Vector2i] = []
	var next_leaper := 0
	reached[start] = true
	while open:
		var cell: Vector2i = open.pop_back()
		visited.append(cell)
		if cell in _things:
			touched[cell] = true
		for side in [Vector2i.LEFT, Vector2i.RIGHT]:
			_reach(cell + side, open)
		while open.is_empty() and next_leaper < visited.size():
			if _has_news_near(visited[next_leaper]):
				for landing in _landings(visited[next_leaper]):
					_reach(landing, open)
			next_leaper += 1
	_find_dead_ends()


## Where the leap ends, or NOWHERE if it ends badly. `gone`: moving platforms are elsewhere.
func fly(from: Vector2i, side: int, leap: Leap, gone := false) -> Vector2i:
	var run := Player.RUN_SPEED * effort
	var x := (from.x + 0.5) * TILE + side * 30.0
	if leap.speed == 0.0:
		x = (from.x + 0.5) * TILE + side * (TILE / 2.0 + HALF_WIDTH + 1.0)
	var y := (from.y + 1) * TILE
	var velocity := Vector2(side * run, -leap.speed)
	var stop_x := (from.x + side * leap.tiles + 0.5) * TILE
	var dash_ticks := 0
	for tick in MAX_TICKS:
		if tick == leap.air_jump:
			velocity.y = -Player.AIR_JUMP_SPEED * effort
			dash_ticks = 0
		if tick == leap.dash:
			dash_ticks = int(Player.DASH_TIME / DELTA)
		if dash_ticks > 0:
			dash_ticks -= 1
			velocity = Vector2(side * Player.DASH_SPEED * effort, 0.0)
		else:
			var steer := 0.0 if absf(x - stop_x) < 14.0 else signf(stop_x - x)
			velocity.x = move_toward(clampf(velocity.x, -run, run), steer * run, Player.AIR_ACCELERATION * DELTA)
			if tick == leap.let_go and velocity.y < 0.0:
				velocity.y *= Player.SHORT_JUMP
			velocity.y = minf(velocity.y + Player.GRAVITY * DELTA, Player.MAX_FALL_SPEED)
		x = _move_sideways(x, y, velocity)
		var left := int((x - HALF_WIDTH + 1.0) / TILE)
		var right := int((x + HALF_WIDTH - 1.0) / TILE)
		var new_y := y + velocity.y * DELTA
		if velocity.y > 0.0:
			var row := floori(new_y / TILE)
			if row * TILE >= y - 0.01 and not (tick == 0 and leap.speed == 0.0):
				var landing := _landing(x, left, right, row, gone)
				if landing != NOWHERE:
					# Hanging on by the toes one tile past the aim is luck.
					return landing if absi(landing.x - from.x) <= leap.tiles else NOWHERE
		elif velocity.y < 0.0:
			var row := floori((new_y - HEIGHT) / TILE)
			if _is_solid(left, row) or _is_solid(right, row):
				new_y = (row + 1) * TILE + HEIGHT + 0.01
				velocity.y = 0.0
		y = new_y
		if y > (map.size.y + 1) * TILE:
			return NOWHERE
		for row in range(maxi(floori((y - 116.0) / TILE), 0), mini(floori((y - 4.0) / TILE), map.size.y - 1) + 1):
			for column in range(left, right + 1):
				match _special[row * _width + column]:
					THING:
						_touch(Vector2i(column, row), x, y)
					SPIKES:
						if y - 4.0 > (row + 1) * TILE - 40.0:
							return NOWHERE
					SPRING:
						if velocity.y > 0.0 and y - 4.0 > (row + 1) * TILE - 40.0:
							return Vector2i(column, row)
					LIQUID:
						if y - 40.0 > row * TILE:
							return NOWHERE
	return NOWHERE


func _read_cell(cell: Vector2i, i: int) -> void:
	var tile := map.at(cell)
	if "#X/\\".contains(tile):
		_solid[i] = 1
		_floor[i] = 1
	elif "=%".contains(tile):
		_floor[i] = 1
	elif "-|".contains(tile):
		_moving[i] = 1
	elif "oG*CF".contains(tile):
		_special[i] = THING
		_things.append(cell)
	elif tile == "^":
		_special[i] = SPIKES
	elif tile == "S":
		_special[i] = SPRING
	elif tile == "~":
		_special[i] = LIQUID


func _is_solid(x: int, y: int) -> bool:
	return x < 0 or x >= _width or (y >= 0 and y < map.size.y and _solid[y * _width + x] == 1)


func _is_floor(x: int, y: int, gone := false) -> bool:
	if x < 0 or x >= _width or y < 0 or y >= map.size.y:
		return false
	return _floor[y * _width + x] == 1 or (not gone and _moving[y * _width + x] == 1)


func _reach(cell: Vector2i, open: Array[Vector2i]) -> void:
	if not reached.has(cell) and can_stand(cell):
		reached[cell] = true
		open.append(cell)


func _find_dead_ends() -> void:
	var good := {map.cells("F")[0]: true}
	dead_ends.assign(reached.keys().filter(func(cell: Vector2i) -> bool: return cell not in good))
	dead_ends.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x > b.x)
	var is_better := true
	while is_better:
		is_better = false
		for cell in dead_ends.duplicate():
			if good.has(cell + Vector2i.RIGHT) or good.has(cell + Vector2i.LEFT) \
					or not is_better and _landings(cell).any(func(landing: Vector2i) -> bool: return good.has(landing)):
				good[cell] = true
				dead_ends.erase(cell)
				is_better = true


func _has_news_near(cell: Vector2i) -> bool:
	for other in _standable:
		if absi(other.x - cell.x) <= FAR and other.y >= cell.y - HIGH and not reached.has(other):
			return true
	for thing in _things:
		if absi(thing.x - cell.x) <= FAR and thing.y >= cell.y - HIGH and not touched.has(thing):
			return true
	return false


## Where the player can get from a cell with one leap.
func _landings(cell: Vector2i) -> Array[Vector2i]:
	if _known_landings.has(cell):
		return _known_landings[cell]
	var found: Array[Vector2i] = []
	var is_spring := cell.y >= 0 and _special[cell.y * _width + cell.x] == SPRING
	for side in [-1, 1]:
		for leap in _leaps(SPRING_SPEED if is_spring else Player.JUMP_SPEED):
			if leap.speed == 0.0 and _is_solid(cell.x + side, cell.y):
				continue
			var landing := fly(cell, side, leap)
			if landing != NOWHERE and landing not in found:
				found.append(landing)
				if landing.y + 1 < map.size.y and _moving[(landing.y + 1) * _width + landing.x] == 1:
					landing = fly(cell, side, leap, true)
					if landing != NOWHERE and landing not in found:
						found.append(landing)
	_known_landings[cell] = found
	return found


func _leaps(full_speed: float) -> Array[Leap]:
	var speed := full_speed * effort
	var top := int(speed / Player.GRAVITY / DELTA)
	var leaps: Array[Leap] = []
	if full_speed == Player.JUMP_SPEED:
		for tiles in [0, 1, 2, MAX_TICKS]:
			leaps.append(Leap.new(0.0, NEVER, NEVER, NEVER, tiles))
			leaps.append(Leap.new(speed, 4, NEVER, NEVER, tiles))
	for tiles in [0, 1, 2, 3, 4, 5, 6, 7, 8, MAX_TICKS]:
		leaps.append(Leap.new(speed, NEVER, NEVER, NEVER, tiles))
		for air_jump in [top, top + 10, top + 20]:
			leaps.append(Leap.new(speed, NEVER, air_jump, NEVER, tiles))
	for dash in [top - 4, top + 6]:
		leaps.append(Leap.new(speed, NEVER, NEVER, dash, MAX_TICKS))
	for air_jump in [top, top + 10, top + 20]:
		leaps.append(Leap.new(speed, NEVER, air_jump, air_jump + 18, MAX_TICKS))
		leaps.append(Leap.new(speed, NEVER, air_jump, air_jump + 28, MAX_TICKS))
	return leaps


func _move_sideways(x: float, y: float, velocity: Vector2) -> float:
	var new_x := x + velocity.x * DELTA
	var side := signf(velocity.x)
	var column := floori((new_x + side * HALF_WIDTH) / TILE)
	for row in range(floori((y - HEIGHT + 2.0) / TILE), floori((y - 2.0) / TILE) + 1):
		if _is_solid(column, row):
			return column * TILE - HALF_WIDTH - 0.01 if side > 0.0 else (column + 1) * TILE + HALF_WIDTH + 0.01
	return new_x


func _landing(x: float, left: int, right: int, row: int, gone: bool) -> Vector2i:
	var middle := clampi(int(x / TILE), left, right)
	for column in [middle, left, right]:
		if _is_floor(column, row, gone):
			return Vector2i(column, row - 1)
	return NOWHERE


func _touch(thing: Vector2i, x: float, y: float) -> void:
	var is_flag := "CF".contains(map.at(thing))
	var center := (Vector2(thing) + Vector2(0.5, 0.5)) * TILE
	if is_flag or absf(x - center.x) < 70.0 and center.y + 40.0 > y - 116.0 and center.y - 40.0 < y - 4.0:
		touched[thing] = true
