class_name PauseMenu
extends CanvasLayer
## Stops the level until it is closed.

@onready var _panel: Control = $Panel
@onready var _rows: Control = $Panel/Rows
@onready var _settings: SettingsPanel = $Settings


func _ready() -> void:
	hide()
	_settings.closed.connect(_show_menu)
	$Panel/Rows/Resume.pressed.connect(close)
	$Panel/Rows/Restart.pressed.connect(func() -> void: Screens.play_level(Screens.level))
	$Panel/Rows/Settings.pressed.connect(_open_settings)
	$Panel/Rows/Quit.pressed.connect(Screens.go.bind(Screens.TITLE))


func _unhandled_input(event: InputEvent) -> void:
	if visible and not Screens.is_busy and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		close()


func open() -> void:
	get_tree().paused = true
	show()
	_show_menu()


func close() -> void:
	hide()
	get_tree().paused = false


func _show_menu() -> void:
	_panel.show()
	Menu.appear(_rows.get_children())
	$Panel/Rows/Resume.grab_focus()


func _open_settings() -> void:
	_panel.hide()
	_settings.open()
