extends Node2D
## The first screen.

@onready var _menu: Control = $Ui/Menu
@onready var _settings: SettingsPanel = $Ui/Settings


func _ready() -> void:
	Sound.start_music()
	_menu.get_node("Play").pressed.connect(func() -> void: Screens.play_level(Save.first_unfinished()))
	_menu.get_node("Levels").pressed.connect(Screens.go.bind(Screens.LEVEL_SELECT))
	_menu.get_node("Settings").pressed.connect(_open_settings)
	_menu.get_node("Quit").pressed.connect(_quit)
	_settings.closed.connect(_show_menu.bind("Settings"))
	_show_menu("Play")


func _show_menu(focused: String) -> void:
	_menu.show()
	Menu.appear(_menu.get_children())
	_menu.get_node(focused).grab_focus()


func _quit() -> void:
	Sound.stop_music()
	Screens.cover(get_tree().quit)


func _open_settings() -> void:
	_menu.hide()
	_settings.open()
