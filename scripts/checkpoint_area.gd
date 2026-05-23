extends Area2D

## Mid-level respawn marker. Touching it saves progress for pit falls.

@export var flag_color := Color(0.35, 0.75, 1.0, 1.0)

var _activated := false

@onready var _pole: ColorRect = $Pole
@onready var _flag: ColorRect = $Flag


func _ready() -> void:
	monitoring = true
	body_entered.connect(_on_body_entered)
	_pole.color = flag_color.darkened(0.25)
	_flag.color = flag_color


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if GameManager.state != "playing":
		return
	GameManager.set_checkpoint(global_position + Vector2(0.0, -40.0))
	if _activated:
		return
	_activated = true
	_flag.color = Color(0.3, 1.0, 0.45)
	GameManager.play_sfx("coin")
	var tween := create_tween()
	tween.tween_property(_flag, "scale", Vector2(1.25, 1.0), 0.08)
	tween.tween_property(_flag, "scale", Vector2(1.0, 1.0), 0.12)
