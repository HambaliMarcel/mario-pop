extends "res://tests/test_case.gd"
## The level files.

const Reach := preload("res://tests/reach.gd")
const GROUND := 1


func test_every_map_loads_without_errors() -> void:
	check(LevelMap.files().size() >= 3, "there are three levels")
	for file in LevelMap.files():
		var map := LevelMap.read(file)
		check(map.errors.is_empty(), "\n".join(map.errors))


func test_a_map_error_names_the_line_and_the_column() -> void:
	var map := LevelMap.parse("name: Test\nground: mud\n\n..?\n###", "test.txt")
	check("test.txt:2:9: ground must be one of: grass, sand, snow" in map.errors, "wrong ground: %s" % map.errors)
	check(map.ground == "grass", "the level still has a look")
	check("test.txt:4:3: unknown tile '?'" in map.errors, "unknown tile: %s" % map.errors)


func test_a_level_that_can_not_be_played_is_an_error() -> void:
	var map := LevelMap.parse("name: Test\nground: grass\ntime: 60\nfast: 30\n\nP^\n#.", "test.txt")
	map.call("_check")
	for error in ["test.txt:6:1: a level must be at least 20 tiles wide and 12 high",
			"test.txt:6:1: a level has 1 of 'F', this one has 0",
			"test.txt:6:2: '^' needs ground under it"]:
		check(error in map.errors, "%s is not in %s" % [error, map.errors])


func test_everything_stands_on_the_ground_and_not_inside_it() -> void:
	for file in LevelMap.files():
		Screens.level = LevelMap.files().find(file)
		var level := LEVEL.instantiate()
		tree.root.add_child(level)
		await ticks(2)
		for thing: Node2D in level.get_node("World").get_children():
			if thing is Area2D:
				_check_place(file, thing)
		level.free()


func test_every_level_can_be_finished_and_everything_in_it_collected() -> void:
	var files := LevelMap.files()
	var searches: Array[Reach] = []
	for file in files:
		searches.append(Reach.new(LevelMap.read(file)))
	# All levels at the same time, because one of them takes some seconds.
	var task := WorkerThreadPool.add_group_task(func(i: int) -> void: searches[i].search(), files.size())
	WorkerThreadPool.wait_for_group_task_completion(task)
	for i in files.size():
		for tile in ["F", "G", "C", "*", "o"]:
			for cell in searches[i].map.cells(tile):
				check(searches[i].touched.has(cell), "%s: nobody gets to '%s' in cell %s" % [files[i], tile, cell])
		check(searches[i].dead_ends.is_empty(), "%s: no way out of %s" % [files[i], searches[i].dead_ends])


func _check_place(file: String, thing: Area2D) -> void:
	var space := thing.get_world_2d().direct_space_state
	var shape: CollisionShape2D = thing.get_node("Shape")
	var inside := PhysicsShapeQueryParameters2D.new()
	inside.shape = shape.shape
	inside.transform = shape.global_transform.scaled_local(Vector2(0.9, 0.9))
	inside.collision_mask = GROUND
	check(space.intersect_shape(inside).is_empty(), "%s: %s at %s is inside the ground" % [file, thing.name, thing.position])
	if thing is Pickup or thing is Enemy and thing.flies:
		return
	var feet: Array[float] = [thing.position.x]
	if thing is Enemy:
		feet = [thing.left, thing.right]
	for x in feet:
		var below := PhysicsPointQueryParameters2D.new()
		below.position = Vector2(x, thing.position.y + 8.0)
		below.collision_mask = GROUND
		check(space.intersect_point(below).size() > 0, "%s: %s at %s has no ground at x %d" % [file, thing.name, thing.position, x])
