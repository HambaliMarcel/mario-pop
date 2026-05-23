extends Label

## Brief floating score text (+10, +100, etc.).

static func spawn(parent: Node, world_pos: Vector2, text: String, color: Color = Color(1.0, 0.95, 0.35)) -> void:
	var popup := Label.new()
	popup.set_script(preload("res://scripts/score_popup.gd"))
	popup.text = text
	popup.add_theme_color_override("font_color", color)
	popup.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	popup.add_theme_constant_override("outline_size", 3)
	popup.add_theme_font_size_override("font_size", 20)
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.position = world_pos + Vector2(-24.0, -48.0)
	parent.add_child(popup)


func _ready() -> void:
	var tween := create_tween()
	tween.tween_property(self, "position:y", position.y - 42.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.55).set_delay(0.15)
	tween.tween_callback(queue_free)
