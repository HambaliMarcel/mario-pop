extends RefCounted
## What all test files share. A test is a function whose name starts with "test_".

const LEVEL := preload("res://scenes/level.tscn")

var tree: SceneTree
var failures: PackedStringArray = []

var _level: Level


func check(is_right: bool, what: String) -> void:
	if not is_right:
		failures.append(what)


func ticks(count: int) -> void:
	for i in count:
		await tree.physics_frame


## Goes on as soon as something has happened, or after ten seconds of game time.
func wait_for(condition: Callable) -> void:
	for i in 600:
		if condition.call():
			return
		await ticks(1)


func wait_for_focus() -> void:
	await wait_for(func() -> bool: return tree.root.gui_get_focus_owner() != null)


## Opens a level that is written like the rows of a level file.
func open_level(rows: String, time := 100) -> Level:
	_level = LEVEL.instantiate()
	_level.map = LevelMap.parse("name: Test\nground: grass\ntime: %d\nfast: 50\n\n%s" % [time, rows.dedent().strip_edges()], "test")
	_level.map.time = time
	tree.root.add_child(_level)
	await ticks(30)
	return _level


## The things of a level that have this script class or this scene name.
func find(kind: Variant) -> Array[Node]:
	return _level.get_node("World").get_children().filter(func(node: Node) -> bool: return is_instance_of(node, kind))


func press(action: String, for_ticks: int) -> void:
	Input.action_press(action)
	await ticks(for_ticks)
	Input.action_release(action)


func clean_up() -> void:
	for action in ["move_left", "move_right", "jump", "dash"]:
		Input.action_release(action)
	tree.paused = false
	if _level:
		_level.free()
		_level = null
	DirAccess.remove_absolute("user://test_save.json")
	# A hit slows the game down for a moment. Wait until one tick is 1/60 of a second again.
	while Engine.time_scale * 60.0 != Engine.physics_ticks_per_second:
		await tree.process_frame
