extends Node

const WIDTH := 1280
const HEIGHT := 720
const HUD_HEIGHT := 104

## Kenney PNGs are 128px; we display at 64px for correct platformer proportions.
const ART_TEX_SIZE := 128
const TILE_SIZE := 64
const ART_SCALE := float(TILE_SIZE) / float(ART_TEX_SIZE)

const GROUND_TOP_Y := 576
const GROUND_TILE_ROWS := 2
const GROUND_BOTTOM_Y := GROUND_TOP_Y + TILE_SIZE * GROUND_TILE_ROWS
const LEVEL_WIDTH := 3840

## Fixed vertical framing: ground sits in the lower third (Mario-style).
const CAMERA_ANCHOR_Y := GROUND_TOP_Y - int(HEIGHT * 0.42)
const CAMERA_BOTTOM_PAD := 24.0

const FLOOR_Y := GROUND_TOP_Y
const PIT_DEATH_Y := GROUND_BOTTOM_Y + 160
const BEE_FEET_Y := 12.0
const COIN_FLOAT_Y := 56.0
const PLAYER_SPRITE_SCALE := ART_SCALE


static func col_x(col: int) -> float:
	return float(col * TILE_SIZE)


static func row_y(row: int) -> float:
	return GROUND_TOP_Y + float(row * TILE_SIZE)


static func platform_top_y(rows_above_ground: int) -> float:
	return row_y(-rows_above_ground)


static func stand_on_surface(surface_y: float, feet_offset: float) -> float:
	return surface_y - feet_offset
