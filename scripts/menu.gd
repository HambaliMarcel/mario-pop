class_name Menu
extends RefCounted
## Things that all menus share.


## Lets the parts of a menu rise into place one after the other.
static func appear(parts: Array[Node]) -> void:
	for i in parts.size():
		var part: Control = parts[i]
		part.offset_transform_enabled = true
		part.offset_transform_position = Vector2(0, 40)
		part.modulate.a = 0.0
		var tween := part.create_tween().set_parallel()
		tween.tween_property(part, "offset_transform_position", Vector2.ZERO, 0.32).set_delay(0.05 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(part, "modulate:a", 1.0, 0.12).set_delay(0.05 * i)


## 83.44 -> "1:23.4"
static func time_text(seconds: float) -> String:
	return "%d:%04.1f" % [seconds / 60.0, fmod(floorf(seconds * 10.0) / 10.0, 60.0)]
