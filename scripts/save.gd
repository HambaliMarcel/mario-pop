extends Node
## Settings and best results, kept in user://save.json. A level is open when the one before it
## has a result. A broken or missing file means a fresh start.

## Stars are kept as bits, so that they can be earned in different runs.
const STAR_FINISHED := 1
const STAR_GEMS := 2
const STAR_FAST := 4

var path := "user://save.json"
var music := 0.7
var effects := 0.8
var fullscreen := false
## Level name -> {"time", "coins", "gems", "score", "stars"}
var results := {}


func _ready() -> void:
	read()
	apply()


func read() -> void:
	results = {}
	var json := JSON.new()
	if not FileAccess.file_exists(path) or json.parse(FileAccess.get_file_as_string(path)) != OK:
		return
	if json.data is not Dictionary:
		return
	var data: Dictionary = json.data
	music = clampf(_number(data, "music", music), 0.0, 1.0)
	effects = clampf(_number(data, "effects", effects), 0.0, 1.0)
	fullscreen = data.get("fullscreen") is bool and data.fullscreen
	if data.get("results") is Dictionary:
		for level: String in data.results:
			if data.results[level] is Dictionary and _number(data.results[level], "time", 0.0) > 0.0:
				results[level] = _clean(data.results[level])


func write() -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"music": music, "effects": effects, "fullscreen": fullscreen, "results": results}, "\t"))


## Puts the settings into effect.
func apply() -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Music"), music)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Effects"), effects)
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if (DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN) != fullscreen:
		DisplayServer.window_set_mode(mode)


## Keeps the better value of every part of a run. Returns the names of the parts that improved.
func record(level: String, run: Dictionary) -> PackedStringArray:
	var improved: PackedStringArray = []
	var best: Dictionary = results.get(level, {"time": 0.0, "coins": 0, "gems": 0, "score": 0, "stars": 0})
	if best.time == 0.0 or run.time < best.time:
		best.time = run.time
		improved.append("time")
	for part in ["coins", "gems", "score"]:
		if run[part] > best[part]:
			best[part] = run[part]
			improved.append(part)
	best.stars |= run.stars
	results[level] = best
	write()
	return improved


func is_open(index: int) -> bool:
	return index == 0 or results.has(LevelMap.files()[index - 1])


func first_unfinished() -> int:
	var files := LevelMap.files()
	for i in files.size():
		if not results.has(files[i]):
			return i
	return 0


func count_stars(stars: int) -> int:
	return (stars & 1) + (stars >> 1 & 1) + (stars >> 2 & 1)


func _clean(result: Dictionary) -> Dictionary:
	var clean := {"time": _number(result, "time", 0.0)}
	for part in ["coins", "gems", "score", "stars"]:
		clean[part] = int(_number(result, part, 0.0))
	return clean


func _number(data: Dictionary, key: String, fallback: float) -> float:
	var value: Variant = data.get(key)
	return maxf(value, 0.0) if value is float or value is int else fallback
