extends "res://tests/test_case.gd"
## Settings and best results.

const RUN := {"time": 50.0, "coins": 10, "gems": 1, "score": 500, "stars": 1}


func test_a_broken_save_file_is_replaced() -> void:
	for text in ["", "{", "[1, 2]", "null", '{"music": "loud", "results": {"1_green_hills": 7, "x": {"time": "fast"}}}']:
		_write_file(text)
		Save.read()
		check(Save.results.is_empty(), "no results from %s" % text)
		check(Save.music >= 0.0 and Save.music <= 1.0, "music volume from %s" % text)
		Save.record("1_green_hills", RUN)
		Save.read()
		check(Save.results.size() == 1, "the file works again after %s" % text)


func test_best_results_only_improve() -> void:
	Save.read()
	check(Save.record("a", RUN) == PackedStringArray(["time", "coins", "gems", "score"]), "the first run is the best")
	var improved := Save.record("a", {"time": 60.0, "coins": 12, "gems": 0, "score": 400, "stars": 4})
	check(improved == PackedStringArray(["coins"]), "only the coins improved, not %s" % improved)
	Save.read()
	check(Save.results.a == {"time": 50.0, "coins": 12, "gems": 1, "score": 500, "stars": 5}, "best of both: %s" % Save.results.a)


func test_levels_open_one_after_the_other() -> void:
	Save.read()
	check(Save.is_open(0) and not Save.is_open(1), "only the first level is open")
	Save.record(LevelMap.files()[0], RUN)
	check(Save.is_open(1) and not Save.is_open(2), "the second level is open")
	check(Save.first_unfinished() == 1, "play goes on with the second level")


func test_settings_are_kept() -> void:
	Save.music = 0.3
	Save.effects = 0.4
	Save.write()
	Save.music = 1.0
	Save.effects = 1.0
	Save.read()
	check(Save.music == 0.3 and Save.effects == 0.4, "volumes are read again")


func _write_file(text: String) -> void:
	FileAccess.open(Save.path, FileAccess.WRITE).store_string(text)
