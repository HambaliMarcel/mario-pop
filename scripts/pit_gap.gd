extends Area2D

## Kill zone placed in horizontal gaps between ground platforms.


func _ready() -> void:
	monitoring = true
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if GameManager.state != "playing":
		return
	if body.has_method("die_in_gap"):
		body.die_in_gap()
