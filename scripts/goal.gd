class_name Goal
extends Area2D
## The flag at the end of a level.

signal reached


func touch(_player: Player) -> void:
	reached.emit()
