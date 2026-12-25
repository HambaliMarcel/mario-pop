extends SceneTree
## Runs all tests and quits with exit code 1 if one of them fails.
## godot --headless --path . --script res://tests/run_tests.gd
## A fresh clone has to be imported once before: godot --headless --path . --import

const FILES: Array[String] = ["test_maps", "test_player", "test_level", "test_screens", "test_save"]
## Game time passes this many times faster than real time.
const SPEED := 20.0


## Collects errors, because an error that nobody looks at is a failed test too.
class ErrorCatcher:
	extends Logger

	var errors: PackedStringArray = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _notify: bool, type: int, _traces: Array) -> void:
		if type != ERROR_TYPE_WARNING:
			errors.append("%s:%d: %s" % [file, line, rationale if rationale else code])


func _initialize() -> void:
	# If the run itself breaks it returns nothing, and this still ends the game.
	quit(0 if await _run_all() else 1)


func _run_all() -> bool:
	var catcher := ErrorCatcher.new()
	OS.add_logger(catcher)
	Engine.physics_ticks_per_second = int(60 * SPEED)
	await process_frame
	root.get_node("Save").path = "user://test_save.json"
	var passed := 0
	var failed := 0
	for file in FILES:
		var tests: RefCounted = load("res://tests/%s.gd" % file).new()
		tests.tree = self
		for method in tests.get_method_list():
			if not method.name.begins_with("test_"):
				continue
			tests.failures = PackedStringArray()
			await tests.call(method.name)
			await tests.clean_up()
			var failures: PackedStringArray = tests.failures + catcher.errors
			catcher.errors = PackedStringArray()
			if failures:
				failed += 1
				print("FAILED  %s %s\n        %s" % [file, method.name, "\n        ".join(failures)])
			else:
				passed += 1
				print("ok      %s %s" % [file, method.name])
	print("%d passed, %d failed, %.1f s" % [passed, failed, Time.get_ticks_msec() / 1000.0])
	root.get_node("Sound").stop_music()
	await create_timer(0.3, true, false, true).timeout
	return failed == 0


## The level slows the game down for a moment when something is hit and then sets the normal speed.
func _process(_delta: float) -> bool:
	if Engine.time_scale == 1.0:
		Engine.time_scale = SPEED
	return false
