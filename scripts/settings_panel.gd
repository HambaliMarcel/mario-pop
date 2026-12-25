class_name SettingsPanel
extends PanelContainer
## Volume and fullscreen, for the title and the pause menu. Changes take effect at once and are
## saved when the panel closes.

signal closed

@onready var _music: Slider = $Rows/Music/Slider
@onready var _effects: Slider = $Rows/Effects/Slider
@onready var _fullscreen: Button = $Rows/Fullscreen


func _ready() -> void:
	hide()
	_music.value_changed.connect(_on_music_changed)
	_effects.value_changed.connect(_on_effects_changed)
	_fullscreen.pressed.connect(_on_fullscreen_pressed)
	$Rows/Back.pressed.connect(close)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		close()


func open() -> void:
	_music.set_value_no_signal(Save.music)
	_effects.set_value_no_signal(Save.effects)
	_show_fullscreen()
	show()
	Menu.appear($Rows.get_children())
	_music.grab_focus()


func close() -> void:
	Save.write()
	hide()
	closed.emit()


func _on_music_changed(value: float) -> void:
	Save.music = value
	Save.apply()


func _on_effects_changed(value: float) -> void:
	Save.effects = value
	Save.apply()
	Sound.play("coin")


func _on_fullscreen_pressed() -> void:
	Save.fullscreen = not Save.fullscreen
	Save.apply()
	_show_fullscreen()


func _show_fullscreen() -> void:
	_fullscreen.text = "Fullscreen: %s" % ("on" if Save.fullscreen else "off")
