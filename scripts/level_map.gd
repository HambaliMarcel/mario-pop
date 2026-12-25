class_name LevelMap
extends RefCounted
## A level written as text. A file in levels/ starts with "key: value" lines, then an empty line,
## then the map: one character is one tile, an empty line is a row of air. Rows may be shorter
## than the widest one. To add a level, add a file; levels are played in the order of their names.
##
##   #  ground                              P  start
##   /  slope up to the right               C  checkpoint
##   \  slope down to the right             F  flag, the end of the level
##   =  thin platform, open from below      o  coin
##   X  crate                               G  gem, three in every level
##   ~  water or lava                       *  star power
##   ^  spikes                              b  bee, flies
##   S  spring                              s  slime, walks
##   %  logs that fall when stepped on      w  saw, must not be stomped
##   -  path of a platform going sideways   1  hint: run        4  hint: stomp
##   |  path of a platform going up, down   2  hint: jump       5  hint: dash
##   .  air                                 3  hint: jump twice
##
##   Scenery:  , small plant   ; big plant   : stone or mushroom   f fence
##             > arrow sign    e exit sign   t T tall plants
##
## Keys: name; ground (grass, sand or snow); time (seconds on the clock); fast (finish within this
## many seconds for a star). A map must fill the screen: 20 tiles wide and 12 high, or more.

const DIR := "res://levels"
const TILES := "#/\\=X~^S%-|.PCFoG*bsw12345,;:f>etT"
const GROUNDS: Array[String] = ["grass", "sand", "snow"]
const MIN_SIZE := Vector2i(20, 12)
const PLATFORM_WIDTH := 2
## What has to stand on something.
const STANDING := "PCF^Ssw,;:f>etT"
const FLOORS := "#X="
## How many of a tile a level must have.
const COUNTS := {"P": 1, "F": 1, "G": 3}

var name := ""
var ground := "grass"
var time := 0.0
var fast := 0.0
var size := Vector2i.ZERO
var errors: PackedStringArray = []

var _file := ""
var _rows: PackedStringArray = []
var _first_row_line := 0


## The names of all levels, without folder and extension, in playing order.
static func files() -> PackedStringArray:
	var found: PackedStringArray = []
	for file in DirAccess.get_files_at(DIR):
		if file.ends_with(".txt"):
			found.append(file.get_basename())
	found.sort()
	return found


## Reads a level and checks that it can be played. Look at `errors` before using it.
static func read(level: String) -> LevelMap:
	var path := "%s/%s.txt" % [DIR, level]
	var map := parse(FileAccess.get_file_as_string(path), path)
	map._check()
	return map


## Turns text into a map. Wrong characters and keys end up in `errors`.
static func parse(text: String, file: String) -> LevelMap:
	var map := LevelMap.new()
	map._file = file
	var lines := text.replace("\r", "").strip_edges(false, true).split("\n")
	var split := lines.find("")
	if split < 0:
		map._add_error(1, 1, "an empty line must separate the keys from the map")
		return map
	for i in split:
		map._read_key(lines[i], i + 1)
	map._rows = lines.slice(split + 1)
	map._first_row_line = split + 2
	map.size.y = map._rows.size()
	for y in map.size.y:
		map.size.x = maxi(map.size.x, map._rows[y].length())
		for x in map._rows[y].length():
			if not TILES.contains(map._rows[y][x]):
				map._add_cell_error(Vector2i(x, y), "unknown tile '%s'" % map._rows[y][x])
	return map


## The tile in a cell. Everything outside the map is air.
func at(cell: Vector2i) -> String:
	if cell.y < 0 or cell.y >= size.y or cell.x < 0 or cell.x >= _rows[cell.y].length():
		return "."
	return _rows[cell.y][cell.x]


func cells(tile: String) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for y in size.y:
		var x := _rows[y].find(tile)
		while x >= 0:
			found.append(Vector2i(x, y))
			x = _rows[y].find(tile, x + 1)
	return found


## Every unbroken line of a tile in one direction, as [first cell, length].
func runs(tile: String, step: Vector2i) -> Array:
	var found := []
	for cell in cells(tile):
		if at(cell - step) != tile:
			var length := 1
			while at(cell + step * length) == tile:
				length += 1
			found.append([cell, length])
	return found


func _read_key(line: String, number: int) -> void:
	var key := line.get_slice(":", 0).strip_edges()
	var value := line.substr(line.find(":") + 1).strip_edges()
	var column := line.length() - value.length() + 1
	match key:
		"name":
			name = value
		"ground":
			if value in GROUNDS:
				ground = value
			else:
				_add_error(number, column, "ground must be one of: " + ", ".join(GROUNDS))
		"time", "fast":
			set(key, value.to_float())
			if value.to_float() <= 0.0:
				_add_error(number, column, "%s must be a number of seconds" % key)
		_:
			_add_error(number, 1, "unknown key '%s'" % key)


func _check() -> void:
	if name.is_empty() or time <= 0.0 or fast <= 0.0:
		_add_error(1, 1, "a level needs the keys name, ground, time and fast")
	if size.x < MIN_SIZE.x or size.y < MIN_SIZE.y:
		_add_cell_error(Vector2i.ZERO, "a level must be at least %d tiles wide and %d high" % [MIN_SIZE.x, MIN_SIZE.y])
	for tile: String in COUNTS:
		var found := cells(tile)
		if found.size() != COUNTS[tile]:
			var where: Vector2i = found.back() if found else Vector2i.ZERO
			_add_cell_error(where, "a level has %d of '%s', this one has %d" % [COUNTS[tile], tile, found.size()])
	for tile in STANDING:
		for cell in cells(tile):
			if not FLOORS.contains(at(cell + Vector2i.DOWN)):
				_add_cell_error(cell, "'%s' needs ground under it" % tile)
	for slope in ["/", "\\"]:
		for cell in cells(slope):
			if at(cell + Vector2i.DOWN) != "#":
				_add_cell_error(cell, "a slope needs ground under it")
	for run in runs("-", Vector2i.RIGHT):
		if run[1] <= PLATFORM_WIDTH:
			_add_cell_error(run[0], "the path must be longer than the platform, %d tiles" % PLATFORM_WIDTH)
	for run in runs("|", Vector2i.DOWN):
		if run[1] < 2:
			_add_cell_error(run[0], "the path of a lift must be 2 tiles or more")


func _add_cell_error(cell: Vector2i, message: String) -> void:
	_add_error(_first_row_line + cell.y, cell.x + 1, message)


func _add_error(line: int, column: int, message: String) -> void:
	errors.append("%s:%d:%d: %s" % [_file, line, column, message])
