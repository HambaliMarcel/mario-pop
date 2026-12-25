extends Area2D
## Hurts whoever stands in it.


func touch(player: Player) -> void:
	player.hurt(global_position)
