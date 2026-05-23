extends Area2D

@export var damage_per_tick := 8
@export var tick_interval := 0.35

var _cooldown := 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	monitoring = true


func _physics_process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if _cooldown > 0.0:
		return
	for body in get_overlapping_bodies():
		if body.is_in_group("player"):
			if body.has_method("receive_damage"):
				body.receive_damage(damage_per_tick)
			_cooldown = tick_interval
			break


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("receive_damage"):
			body.receive_damage(damage_per_tick)
		_cooldown = tick_interval
