class_name GameButton
extends Button
## A menu button. Pointing at it with the mouse is the same as moving the focus to it.


func _ready() -> void:
	offset_transform_enabled = true
	mouse_entered.connect(_on_mouse_entered)
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_grow.bind(1.0))
	button_down.connect(_grow.bind(0.97))
	button_up.connect(_grow.bind(1.06))
	pressed.connect(Sound.play.bind("select"))


func _on_mouse_entered() -> void:
	if not disabled:
		grab_focus()


func _on_focus_entered() -> void:
	if not Screens.is_busy:
		Sound.play("move")
	_grow(1.06)


func _grow(size_factor: float) -> void:
	create_tween().tween_property(self, "offset_transform_scale", Vector2(size_factor, size_factor), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
