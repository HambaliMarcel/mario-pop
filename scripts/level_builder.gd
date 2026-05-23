extends RefCounted
class_name LevelBuilder

const TILE := ViewConfig.TILE_SIZE
const GROUND_TOP := ViewConfig.GROUND_TOP_Y
const LEVEL_WIDTH := ViewConfig.LEVEL_WIDTH
const SCALE := ViewConfig.ART_SCALE

const PLATFORM_SCENE := preload("res://scenes/grass_platform.tscn")
const SPIKE_SCRIPT := preload("res://scripts/spike_hazard.gd")
const ENEMY_SCENE := preload("res://scenes/bee_enemy.tscn")
const COIN_SCRIPT := preload("res://scripts/coin_pickup.gd")
const CHECKPOINT_SCRIPT := preload("res://scripts/checkpoint_area.gd")
const PIT_GAP_SCRIPT := preload("res://scripts/pit_gap.gd")

# Ground: [start_col, length_cols]
const GROUND: Array = [
	[0, 8],
	[9, 6],
	[16, 7],
	[24, 8],
	[33, 7],
]

# Floating: [start_col, rows_above_ground, width_cols, height_rows]
const FLOATING: Array = [
	[3, 2, 3, 2],
	[12, 2, 3, 2],
	[20, 2, 2, 2],
	[28, 2, 3, 2],
	[36, 2, 4, 2],
]

const SPIKES: Array = [
	[8, 1],
	[15, 1],
	[23, 1],
	[32, 1],
]

const ENEMIES: Array = [
	[5, 0, 2],
	[13, 2, 2],
	[22, 0, 2],
	[30, 2, 2],
	[38, 0, 2],
]

const CHECKPOINTS: Array = [
	[17, 0],
	[34, 0],
]


static func build(parent: Node2D, goal: Area2D) -> void:
	for spec in GROUND:
		_spawn_platform(parent, _col_x(int(spec[0])), GROUND_TOP, int(spec[1]), ViewConfig.GROUND_TILE_ROWS)
	_spawn_ground_pit_gaps(parent)
	for spec in FLOATING:
		var top_y := int(ViewConfig.platform_top_y(int(spec[1])))
		_spawn_platform(parent, _col_x(int(spec[0])), top_y, int(spec[2]), int(spec[3]))
	for spec in SPIKES:
		_spawn_spikes(parent, _col_x(int(spec[0])), int(spec[1]))
	for spec in ENEMIES:
		_spawn_enemy_on_row(parent, int(spec[0]), int(spec[1]), int(spec[2]))
	_spawn_floating_coins(parent)
	for spec in CHECKPOINTS:
		_spawn_checkpoint(parent, _col_x(int(spec[0])) + TILE * 0.5, GROUND_TOP)
	goal.global_position = Vector2(_col_x(38) + 32.0, GROUND_TOP - 96.0)


static func _col_x(col: int) -> int:
	return col * TILE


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
	var surface_y := ViewConfig.platform_top_y(rows_above) if rows_above > 0 else float(GROUND_TOP)
	var x := _col_x(col) + TILE * 0.5
	var y := ViewConfig.stand_on_surface(surface_y, ViewConfig.BEE_FEET_Y)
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
		var surface_y := ViewConfig.platform_top_y(rows_above)
		var coin_y := surface_y - ViewConfig.COIN_FLOAT_Y
		var count := mini(width, 3)
		for i in range(count):
			var cx := _col_x(col0) + TILE * (0.5 + float(i))
			_spawn_coin(parent, cx, coin_y)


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


static func _spawn_pit_gap(parent: Node2D, x_start: int, x_end: int) -> void:
	var width := float(x_end - x_start)
	var pit := Area2D.new()
	pit.position = Vector2(x_start, GROUND_TOP)
	pit.set_script(PIT_GAP_SCRIPT)

	var visual := ColorRect.new()
	visual.color = Color(0.05, 0.08, 0.16, 1.0)
	visual.size = Vector2(width, TILE * 2.5)
	visual.position = Vector2(0.0, 0.0)
	pit.add_child(visual)

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, TILE * 2.5)
	col.shape = shape
	col.position = Vector2(width * 0.5, TILE * 1.25)
	pit.add_child(col)
	parent.add_child(pit)
