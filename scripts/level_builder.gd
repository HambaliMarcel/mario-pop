extends RefCounted
class_name LevelBuilder

const TILE := ViewConfig.TILE_SIZE
const GROUND_TOP := ViewConfig.GROUND_TOP_Y
const LEVEL_WIDTH := ViewConfig.LEVEL_WIDTH
const SCALE := ViewConfig.ART_SCALE

const PLATFORM_SCENE := preload("res://scenes/grass_platform.tscn")
const SPIKE_SCRIPT := preload("res://scripts/spike_hazard.gd")
const ENEMY_SCENE := preload("res://scenes/bee_enemy.tscn")
const SPRING_SCENE := preload("res://scenes/spring_pad.tscn")
const STAR_SCENE := preload("res://scenes/star_pickup.tscn")
const COIN_SCRIPT := preload("res://scripts/coin_pickup.gd")
const CHECKPOINT_SCRIPT := preload("res://scripts/checkpoint_area.gd")
const PIT_GAP_SCRIPT := preload("res://scripts/pit_gap.gd")

# Ground: [start_col, length_cols] — 1-tile gaps get auto bridges
const GROUND: Array = [
	[0, 9],
	[10, 7],
	[18, 7],
	[26, 8],
	[35, 5],
]

# Floating: [start_col, rows_above_ground, width_cols, height_rows]
const FLOATING: Array = [
	[3, 2, 3, 2],
	[12, 2, 3, 2],
	[20, 2, 2, 2],
	[28, 2, 3, 2],
]

# Spikes on platform surfaces only (not in pit gaps)
const SPIKES: Array = [
	[4, 1],
	[13, 1],
	[22, 1],
	[30, 1],
]

const ENEMIES: Array = [
	[5, 0, 2],
	[13, 2, 2],
	[22, 0, 2],
	[30, 2, 2],
	[37, 0, 2],
]

const CHECKPOINTS: Array = [
	[17, 0],
	[31, 0],
]

const SPRINGS: Array = [
	[10, 2],
	[25, 2],
]

const STARS: Array = [
	[20, 2],
]

const PIT_COINS: Array = [
	[0, 3],
	[2, 4],
]


static func build(parent: Node2D, goal: Area2D) -> void:
	for spec in GROUND:
		_spawn_platform(parent, _col_x(int(spec[0])), GROUND_TOP, int(spec[1]), ViewConfig.GROUND_TILE_ROWS)
	_spawn_ground_pit_gaps(parent)
	for spec in FLOATING:
		var top_y := int(_platform_top_y(int(spec[1])))
		_spawn_platform(parent, _col_x(int(spec[0])), top_y, int(spec[2]), int(spec[3]))
	for spec in SPIKES:
		_spawn_spikes(parent, _col_x(int(spec[0])), int(spec[1]))
	for spec in ENEMIES:
		_spawn_enemy_on_row(parent, int(spec[0]), int(spec[1]), int(spec[2]))
	_spawn_floating_coins(parent)
	_spawn_pit_coin_arches(parent)
	for spec in SPRINGS:
		_spawn_spring(parent, int(spec[0]), int(spec[1]))
	for spec in STARS:
		_spawn_star(parent, int(spec[0]), int(spec[1]))
	for spec in CHECKPOINTS:
		_spawn_checkpoint(parent, _col_x(int(spec[0])) + TILE * 0.5, GROUND_TOP)
	_configure_goal(goal)


static func _col_x(col: int) -> int:
	return col * TILE


static func _platform_top_y(rows_above_ground: int) -> float:
	return float(GROUND_TOP - rows_above_ground * TILE)


static func _stand_on_surface(surface_y: float, feet_offset: float) -> float:
	return surface_y - feet_offset


static func _configure_goal(goal: Area2D) -> void:
	var finish_x := _col_x(38) + TILE * 0.5
	goal.global_position = Vector2(finish_x, GROUND_TOP)
	var flag := goal.get_node_or_null("FlagSprite") as Sprite2D
	if flag:
		flag.position = Vector2(-16, -128)
		flag.scale = Vector2(SCALE, SCALE)
		flag.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var col := goal.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col:
		col.position = Vector2(8, -56)


static func _spawn_platform(parent: Node2D, x: int, y: int, tiles: int, dirt: int) -> void:
	var plat: StaticBody2D = PLATFORM_SCENE.instantiate()
	plat.position = Vector2(x, y)
	parent.add_child(plat)
	if plat.has_method("configure"):
		plat.configure(tiles, dirt)


static func _spawn_spikes(parent: Node2D, x: int, tiles: int) -> void:
	var area := Area2D.new()
	area.position = Vector2(x, GROUND_TOP + TILE)
	area.set_script(SPIKE_SCRIPT)
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(tiles * TILE, 32.0)
	col.shape = shape
	col.position = Vector2(shape.size.x * 0.5, 16.0)
	area.add_child(col)
	for i in range(tiles):
		var spike := Sprite2D.new()
		spike.texture = preload("res://assets/game/hazards/spikes.png")
		spike.centered = false
		spike.scale = Vector2(SCALE, SCALE)
		spike.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spike.position = Vector2(i * TILE, 0)
		area.add_child(spike)
	parent.add_child(area)


static func _spawn_enemy_on_row(parent: Node2D, col: int, rows_above: int, patrol_tiles: int) -> void:
	var surface_y := _platform_top_y(rows_above) if rows_above > 0 else float(GROUND_TOP)
	var x := _col_x(col) + TILE * 0.5
	var y := _stand_on_surface(surface_y, ViewConfig.BEE_FEET_Y)
	_spawn_enemy(parent, int(x), int(y), patrol_tiles * TILE)


static func _spawn_enemy(parent: Node2D, x: int, y: int, patrol: int) -> void:
	var bee = ENEMY_SCENE.instantiate()
	bee.global_position = Vector2(x, y)
	bee.set("patrol_distance", patrol)
	parent.add_child(bee)


static func _spawn_coin(parent: Node2D, x: float, y: float) -> void:
	var coin := Area2D.new()
	coin.set_script(COIN_SCRIPT)
	coin.position = Vector2(x, y)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	coin.add_child(sprite)
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 10.0
	col.shape = shape
	col.position = Vector2(0.0, -8.0)
	coin.add_child(col)
	parent.add_child(coin)


static func _spawn_floating_coins(parent: Node2D) -> void:
	for spec in FLOATING:
		var col0 := int(spec[0])
		var width := int(spec[2])
		var rows_above := int(spec[1])
		var surface_y := _platform_top_y(rows_above)
		var coin_y := surface_y - ViewConfig.COIN_FLOAT_Y
		var count := mini(width, 3)
		for i in range(count):
			var cx := _col_x(col0) + TILE * (0.5 + float(i))
			_spawn_coin(parent, cx, coin_y)


static func _spawn_pit_coin_arches(parent: Node2D) -> void:
	var spans: Array = []
	for spec in GROUND:
		var x0 := _col_x(int(spec[0]))
		var x1 := x0 + int(spec[1]) * TILE
		spans.append([x0, x1])
	spans.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))

	for spec in PIT_COINS:
		var gap_idx := int(spec[0])
		var count := int(spec[1])
		if gap_idx < 0 or gap_idx >= spans.size() - 1:
			continue
		var gap_start := int(spans[gap_idx][1])
		var gap_end := int(spans[gap_idx + 1][0])
		var gap_center := (gap_start + gap_end) * 0.5
		var arch_y := GROUND_TOP - ViewConfig.COIN_FLOAT_Y - 24.0
		var spacing := 36.0
		var start_x := gap_center - spacing * (count - 1) * 0.5
		for i in range(count):
			_spawn_coin(parent, start_x + spacing * i, arch_y)


static func _spawn_spring(parent: Node2D, col: int, rows_above: int) -> void:
	var surface_y := _platform_top_y(rows_above) if rows_above > 0 else float(GROUND_TOP)
	var spring: Area2D = SPRING_SCENE.instantiate()
	spring.global_position = Vector2(_col_x(col) + TILE * 0.5, surface_y - 8.0)
	parent.add_child(spring)


static func _spawn_star(parent: Node2D, col: int, rows_above: int) -> void:
	var surface_y := _platform_top_y(rows_above)
	var star: Area2D = STAR_SCENE.instantiate()
	star.global_position = Vector2(_col_x(col) + TILE * 0.5, surface_y - ViewConfig.COIN_FLOAT_Y - 20.0)
	parent.add_child(star)


static func _spawn_checkpoint(parent: Node2D, x: float, surface_y: float) -> void:
	var cp := Area2D.new()
	cp.position = Vector2(x, surface_y)
	cp.set_script(CHECKPOINT_SCRIPT)
	var pole := ColorRect.new()
	pole.name = "Pole"
	pole.custom_minimum_size = Vector2(4, 48)
	pole.position = Vector2(-2, -48)
	cp.add_child(pole)
	var flag := ColorRect.new()
	flag.name = "Flag"
	flag.custom_minimum_size = Vector2(20, 12)
	flag.position = Vector2(3, -46)
	cp.add_child(flag)
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(24, 52)
	col.shape = shape
	col.position = Vector2(0, -26)
	cp.add_child(col)
	parent.add_child(cp)


static func _spawn_ground_pit_gaps(parent: Node2D) -> void:
	var spans: Array = []
	for spec in GROUND:
		var x0 := _col_x(int(spec[0]))
		var x1 := x0 + int(spec[1]) * TILE
		spans.append([x0, x1])
	spans.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))

	for i in range(spans.size() - 1):
		var gap_start := int(spans[i][1])
		var gap_end := int(spans[i + 1][0])
		if gap_end > gap_start:
			_spawn_pit_gap(parent, gap_start, gap_end)
			_spawn_gap_bridge(parent, gap_start, gap_end)


static func _spawn_gap_bridge(parent: Node2D, x_start: int, x_end: int) -> void:
	var width := x_end - x_start
	if width < TILE:
		return
	var bridge_x := x_start + int((width - TILE) * 0.5)
	_spawn_platform(parent, bridge_x, GROUND_TOP, 1, 1)


static func _spawn_pit_gap(parent: Node2D, x_start: int, x_end: int) -> void:
	var width := float(x_end - x_start)
	var pit := Area2D.new()
	pit.position = Vector2(x_start, GROUND_TOP + TILE)
	pit.set_script(PIT_GAP_SCRIPT)
	pit.collision_layer = 0
	pit.collision_mask = 1

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, 96.0)
	col.shape = shape
	col.position = Vector2(width * 0.5, 48.0)
	pit.add_child(col)
	parent.add_child(pit)
