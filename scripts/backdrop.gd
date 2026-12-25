class_name Backdrop
extends Node2D
## A small piece of a level behind the title and the ending. Nobody can play in it.

@export_multiline var map_text := ""
## The hero hops for joy instead of standing still.
@export var is_happy := false


func _ready() -> void:
	var map := LevelMap.parse(map_text, scene_file_path)
	LevelBuilder.build(map, $World)
	$Background.set_look(map)
	$Player.place(LevelBuilder.feet(map.cells("P")[0]))
	$Player.is_cheering = is_happy
	$Player.is_frozen = not is_happy
	var bottom := map.size.y * LevelBuilder.TILE
	$Camera.position = Vector2(map.size.x * LevelBuilder.TILE / 2.0, bottom - Level.VIEW_HEIGHT / 2.0)
