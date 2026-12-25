extends Control
## A card for every level.

const CARD := preload("res://scenes/level_card.tscn")

@onready var _cards: Control = $Scroll/Margin/Cards


func _ready() -> void:
	Sound.start_music()
	for i in LevelMap.files().size():
		var card: LevelCard = CARD.instantiate()
		_cards.add_child(card)
		card.show_level(i)
	$Back.pressed.connect(Screens.go.bind(Screens.TITLE))
	Menu.appear(_cards.get_children())
	# The cards get their places first, so that the list can scroll to the right one.
	await get_tree().process_frame
	_cards.get_child(Save.first_unfinished()).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Screens.go(Screens.TITLE)
