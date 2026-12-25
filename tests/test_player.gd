extends "res://tests/test_case.gd"
## How the player moves.

const Reach := preload("res://tests/reach.gd")
const FLAT := """
	P.............................
	##############################"""
const LEDGE := """
	P.............
	###...........
	###...........
	###...........
	##############"""


func test_jumps_go_at_least_as_far_as_the_search_expects() -> void:
	var top := int(Player.JUMP_SPEED / Player.GRAVITY * 60.0)
	for plan in [[-1, -1], [top, -1], [top + 10, top + 28], [-1, top - 4]]:
		var level := await open_level(FLAT)
		var reach := Reach.new(level.map)
		var expected := reach.fly(Vector2i(4, 0), 1, Reach.Leap.new(Player.JUMP_SPEED * reach.effort, -1, plan[0], plan[1], 150))
		await _leap_from_cell_4(level, plan[0], plan[1])
		var cell := int(level.player.position.x / LevelBuilder.TILE)
		check(cell >= expected.x and cell <= expected.x + 2, "leap %s ends in column %d, the search says %d" % [plan, cell, expected.x])
		await clean_up()


func test_a_short_press_gives_a_low_jump() -> void:
	var level := await open_level(FLAT)
	var low := await _jump_height(level, 3)
	var high := await _jump_height(level, 40)
	check(low < 0.6 * high, "short press %d, long press %d" % [low, high])
	check(high > 2.3 * LevelBuilder.TILE, "a full jump gets on a block of two tiles: %d" % high)


func test_a_jump_still_works_just_after_a_ledge() -> void:
	var level := await open_level(LEDGE)
	Input.action_press("move_right")
	await wait_for(func() -> bool: return not level.player.is_on_floor())
	await ticks(3)
	Input.action_press("jump")
	await ticks(2)
	check(level.player.velocity.y < -1500.0, "a full jump, not an air jump: %d" % level.player.velocity.y)


func test_a_jump_pressed_just_before_landing_is_not_lost() -> void:
	var level := await open_level(LEDGE)
	level.player.position = LevelBuilder.feet(Vector2i(8, 2))
	level.player.set("_has_air_jump", false)
	await wait_for(func() -> bool: return level.player.position.y >= 3.7 * LevelBuilder.TILE)
	check(not level.player.is_on_floor(), "still in the air")
	await press("jump", 6)
	check(level.player.velocity.y < -1000.0, "jumps after landing: %d" % level.player.velocity.y)


func test_there_is_one_jump_in_the_air_and_no_second() -> void:
	var level := await open_level(FLAT)
	level.player.position.y -= 12.0 * LevelBuilder.TILE
	await ticks(10)
	await press("jump", 3)
	check(level.player.velocity.y < 0.0, "the first one works: %d" % level.player.velocity.y)
	await ticks(20)
	await press("jump", 3)
	check(level.player.velocity.y > 0.0, "the second one does not: %d" % level.player.velocity.y)


func test_the_left_edge_is_a_wall() -> void:
	var level := await open_level(FLAT)
	await press("move_left", 60)
	check(level.player.position.x > 0.0, "stays inside the level")
	check(level.hearts == Level.MAX_HEARTS and level.is_running, "and does not get hurt")


func _leap_from_cell_4(level: Level, air_jump: int, dash: int) -> void:
	Input.action_press("move_right")
	await wait_for(func() -> bool: return level.player.position.x >= 4.5 * LevelBuilder.TILE + 30.0)
	Input.action_press("jump")
	for tick in 200:
		if tick == air_jump - 1:
			Input.action_release("jump")
		if tick == air_jump:
			Input.action_press("jump")
		if tick == dash:
			Input.action_press("dash")
		await ticks(1)
		if tick > 5 and level.player.is_on_floor():
			return


func _jump_height(level: Level, held_ticks: int) -> float:
	var ground := level.player.position.y
	var top := ground
	Input.action_press("jump")
	for tick in 60:
		if tick == held_ticks:
			Input.action_release("jump")
		await ticks(1)
		top = minf(top, level.player.position.y)
	Input.action_release("jump")
	return ground - top
