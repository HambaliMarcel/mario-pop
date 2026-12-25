extends "res://tests/test_case.gd"
## The rules of the game, each on a map that is just big enough.

const Spikes := preload("res://scripts/spikes.gd")
const SLIME := """
	P..s......
	##########"""


func test_spikes_cost_one_heart_and_then_protect_for_a_moment() -> void:
	var level := await open_level("""
		P...^^^^..
		##########""")
	level.player.place(find(Spikes)[0].position)
	await ticks(20)
	check(level.hearts == 2, "one heart is gone: %d left" % level.hearts)
	check(level.player.is_protected(), "protected after the hit")


func test_a_pit_costs_one_heart_and_leads_back_to_the_checkpoint() -> void:
	for bottom in [".", "~"]:
		var level := await open_level("""
			P..C...%s%s
			######.%s%s""" % [bottom, bottom, bottom, bottom])
		var checkpoint := find(Checkpoint)[0]
		level.player.position = checkpoint.position
		await ticks(5)
		level.player.position = LevelBuilder.feet(Vector2i(7, 1))
		await wait_for(func() -> bool: return level.hearts < Level.MAX_HEARTS)
		check(level.hearts == 2, "one heart is gone: %d left" % level.hearts)
		await wait_for(func() -> bool: return level.player.visible)
		check(level.player.position.distance_to(checkpoint.position) < 30.0, "back at the checkpoint: %s" % level.player.position)
		check(level.player.is_protected(), "with a moment of protection")
		await wait_for(func() -> bool: return level.is_running)
		check(level.is_running, "the game goes on")
		await clean_up()


func test_a_stomp_defeats_an_enemy_and_bounces() -> void:
	var level := await open_level(SLIME)
	var slime: Enemy = find(Enemy)[0]
	_drop_on(level, slime)
	await wait_for(func() -> bool: return level.player.velocity.y < 0.0)
	check(slime.get("_is_defeated"), "the slime is defeated, the player bounces")
	check(level.hearts == Level.MAX_HEARTS and level.score == Level.STOMP_POINTS, "no heart lost, points for the stomp")


func test_a_stomp_works_from_every_height() -> void:
	var level := await open_level("""
		P.................
		..................
		..................
		..................
		..................
		..................
		..................
		##################""")
	for height in range(70, 850, 13):
		var slime: Enemy = preload("res://scenes/slime.tscn").instantiate()
		slime.position = LevelBuilder.feet(Vector2i(8, 6))
		slime.left = slime.position.x
		slime.right = slime.position.x
		level.get_node("World").add_child(slime)
		level.player.place(slime.position - Vector2(0, height))
		await wait_for(func() -> bool: return level.player.velocity.y < 0.0)
		check(slime.get("_is_defeated"), "dropped from %d" % height)
		slime.free()


func test_an_enemy_hurts_from_the_side() -> void:
	var level := await open_level(SLIME)
	var slime: Enemy = find(Enemy)[0]
	level.player.position = slime.position
	await ticks(3)
	check(not slime.get("_is_defeated") and level.hearts == 2, "the player is hurt, the slime is not")


func test_a_saw_can_not_be_stomped() -> void:
	var level := await open_level(SLIME.replace("s", "w"))
	var saw: Enemy = find(Enemy)[0]
	_drop_on(level, saw)
	await wait_for(func() -> bool: return level.hearts < Level.MAX_HEARTS)
	check(not saw.get("_is_defeated") and level.hearts == 2, "the player is hurt, the saw is not")


func test_star_power_defeats_every_enemy_on_contact() -> void:
	var level := await open_level("""
		P*.w......
		##########""")
	level.player.position.x += LevelBuilder.TILE
	await ticks(3)
	check(level.player.star_left > 0.0, "the star gives power")
	level.player.position = find(Enemy)[0].position
	await ticks(3)
	check(find(Enemy)[0].get("_is_defeated") and level.hearts == Level.MAX_HEARTS, "the saw is defeated, nobody is hurt")


func test_a_dash_protects_while_it_lasts() -> void:
	var level := await open_level("""
		P..^......
		##########""")
	level.player.position.x += 2.0 * LevelBuilder.TILE
	await press("dash", 3)
	await ticks(12)
	check(level.player.position.x > 3.8 * LevelBuilder.TILE, "past the spikes: %d" % level.player.position.x)
	check(level.hearts == Level.MAX_HEARTS, "without a scratch")


func test_pause_stops_the_clock_and_the_enemies() -> void:
	var level := await open_level(SLIME)
	_send_action("pause")
	await wait_for(func() -> bool: return tree.paused)
	var time := level.time_left
	var place: Vector2 = find(Enemy)[0].position
	await ticks(60)
	check(tree.paused and level.get_node("PauseMenu").visible, "the pause menu is open")
	check(level.time_left == time and find(Enemy)[0].position == place, "nothing moved")
	_send_action("pause")
	await wait_for(func() -> bool: return level.time_left < time)
	check(not tree.paused and level.time_left < time, "the game goes on")


func test_running_out_of_time_or_hearts_ends_the_run() -> void:
	var level := await open_level(SLIME, 1)
	await wait_for(func() -> bool: return level.get_node("ResultPanel").visible)
	check(level.get_node("ResultPanel").visible and not level.is_running, "time is up")
	await clean_up()
	level = await open_level(SLIME)
	for i in Level.MAX_HEARTS:
		level.player.set("_protect_left", 0.0)
		level.player.hurt(Vector2.ZERO)
	await wait_for(func() -> bool: return level.get_node("ResultPanel").visible)
	check(level.hearts == 0 and level.get_node("ResultPanel").visible, "no hearts left")
	await wait_for_focus()
	check(tree.root.gui_get_focus_owner().name == "Retry", "Retry has the focus")


func test_a_run_ends_only_once() -> void:
	Save.read()
	var level := await open_level("P..F\n####")
	level.hearts = 1
	level.player.hurt(Vector2.ZERO)
	find(Goal)[0].touch(level.player)
	check(Save.results.is_empty(), "the flag comes too late after the last heart")
	await wait_for(func() -> bool: return level.get_node("ResultPanel").visible)
	await clean_up()
	level = await open_level("P..F\n####")
	level.hearts = 1
	find(Goal)[0].touch(level.player)
	level.player.hurt(Vector2.ZERO)
	check(level.hearts == 1, "nobody gets hurt after the flag")
	await wait_for(func() -> bool: return level.get_node("ResultPanel").visible)


func test_the_flag_ends_the_level_and_saves_the_result() -> void:
	Screens.level = 0
	Save.read()
	var level := await open_level("""
		P.oG.F....
		##########""")
	Input.action_press("move_right")
	await wait_for(func() -> bool: return level.get_node("ResultPanel").visible)
	var file := LevelMap.files()[0]
	check(level.get_node("ResultPanel").visible, "the result is shown")
	check(Save.results.has(file) and Save.results[file].coins == 1 and Save.results[file].gems == 1, "and saved: %s" % Save.results)
	await wait_for_focus()
	check(tree.root.gui_get_focus_owner().name == "Next", "Next has the focus")


func test_a_platform_carries_the_player() -> void:
	var level := await open_level("""
		P............
		#--------####""")
	level.player.position = Vector2(2, 1) * LevelBuilder.TILE
	await ticks(10)
	var deck: Node2D = find(MovingPlatform)[0].get_node("Deck")
	var gap := level.player.position.x - deck.global_position.x
	await ticks(100)
	check(level.player.position.x > 3.0 * LevelBuilder.TILE, "it moved")
	check(absf(level.player.position.x - deck.global_position.x - gap) < 12.0, "together with the platform")


func test_logs_drop_and_come_back() -> void:
	var level := await open_level("""
		P...........
		#...%%%....#
		............
		############""")
	level.player.position = LevelBuilder.feet(Vector2i(5, 0))
	await ticks(20)
	check(level.player.is_on_floor() and level.player.position.y < 1.1 * LevelBuilder.TILE, "they hold at first")
	await ticks(60)
	check(level.player.position.y > 2.5 * LevelBuilder.TILE, "then they drop")
	await ticks(200)
	level.player.position = LevelBuilder.feet(Vector2i(5, 0))
	await ticks(15)
	check(level.player.is_on_floor() and level.player.position.y < 1.1 * LevelBuilder.TILE, "and come back")


func test_a_spring_throws_higher_than_a_double_jump() -> void:
	var level := await open_level("""
		............
		............
		............
		............
		............
		............
		P..S........
		############""")
	level.player.position = LevelBuilder.feet(Vector2i(3, 6))
	var top := level.player.position.y
	for i in 60:
		await ticks(1)
		top = minf(top, level.player.position.y)
	check(7.0 * LevelBuilder.TILE - top > 5.0 * LevelBuilder.TILE, "more than five tiles: %d" % (7.0 * LevelBuilder.TILE - top))


func _drop_on(level: Level, enemy: Enemy) -> void:
	level.player.position = enemy.position - Vector2(0, 100)
	level.player.velocity.y = 600.0


func _send_action(action: String) -> void:
	for is_pressed in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = is_pressed
		Input.parse_input_event(event)
