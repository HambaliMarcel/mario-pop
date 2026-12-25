class_name Effects
extends RefCounted
## Small things that appear, move and go away by themselves.

const PUFF := preload("res://assets/game/ui/puff.png")
const SPARK := preload("res://assets/game/ui/spark.png")
const SHRINK := preload("res://assets/game/ui/shrink.tres")
const THEME := preload("res://assets/game/ui/theme.tres")


## Comes from behind the ground and the one who made it.
static func dust(world: Node, where: Vector2, amount: int) -> void:
	var puffs := _burst(world, where, PUFF, amount, 0.4)
	puffs.z_index = -1
	puffs.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	puffs.emission_rect_extents = Vector2(40, 6)
	puffs.color = Color(1, 1, 1, 0.75)
	puffs.direction = Vector2.UP
	puffs.spread = 85.0
	puffs.initial_velocity_min = 60.0
	puffs.initial_velocity_max = 260.0
	puffs.gravity = Vector2(0, -120)


static func sparkle(world: Node, where: Vector2, color: Color) -> void:
	var sparks := _burst(world, where, SPARK, 8, 0.45)
	sparks.color = color
	sparks.spread = 180.0
	sparks.initial_velocity_min = 180.0
	sparks.initial_velocity_max = 420.0
	sparks.damping_min = 500.0
	sparks.damping_max = 700.0


## A fading copy of the player's current frame. `step` is the player's last step: what the screen
## shows is one physics tick old, and the copy must not get ahead of it.
static func ghost(world: Node, sprite: AnimatedSprite2D, step: Vector2) -> void:
	var copy := Sprite2D.new()
	copy.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	copy.offset = sprite.offset
	copy.flip_h = sprite.flip_h
	copy.z_index = -1
	copy.global_transform = sprite.global_transform.translated(-step)
	copy.modulate = Color(0.6, 1.0, 0.95, 0.5)
	world.add_child(copy)
	var tween := copy.create_tween()
	tween.tween_property(copy, "modulate:a", 0.0, 0.28)
	tween.tween_callback(copy.queue_free)


## "+100" that rises and fades.
static func text(world: Node, where: Vector2, words: String) -> void:
	var label := Label.new()
	label.text = words
	label.theme = THEME
	label.theme_type_variation = "WorldLabel"
	label.z_index = 3
	world.add_child(label)
	label.position = where - label.get_minimum_size() * Vector2(0.5, 1.0)
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y - 110.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.3).set_delay(0.4)
	tween.tween_callback(label.queue_free)


static func _burst(world: Node, where: Vector2, texture: Texture2D, amount: int, time: float) -> CPUParticles2D:
	var burst := CPUParticles2D.new()
	burst.position = where
	burst.texture = texture
	burst.amount = amount
	burst.lifetime = time
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.gravity = Vector2.ZERO
	burst.scale_amount_min = 0.5
	burst.scale_amount_max = 1.0
	burst.scale_amount_curve = SHRINK
	burst.finished.connect(burst.queue_free)
	world.add_child(burst)
	return burst
