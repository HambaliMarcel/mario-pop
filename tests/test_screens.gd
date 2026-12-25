extends "res://tests/test_case.gd"
## The menus: each one opens, shows where the focus is and can be used without a mouse.


func test_every_action_has_a_key_and_a_gamepad_button() -> void:
	for action in ["ui_accept", "ui_cancel", "ui_up", "ui_down", "ui_left", "ui_right",
			"move_left", "move_right", "jump", "dash", "pause"]:
		var events := InputMap.action_get_events(action)
		check(events.any(func(event: InputEvent) -> bool: return event is InputEventKey), "%s has a key" % action)
		check(events.any(func(event: InputEvent) -> bool: return event is InputEventJoypadButton), "%s has a gamepad button" % action)


func test_every_button_of_every_menu_can_be_reached_with_the_keyboard() -> void:
	Save.read()
	for file in LevelMap.files():
		Save.record(file, {"time": 50.0, "coins": 10, "gems": 1, "score": 500, "stars": 1})
	for scene in ["title", "level_select", "ending"]:
		var screen: Node = load("res://scenes/%s.tscn" % scene).instantiate()
		tree.root.add_child(screen)
		await wait_for_focus()
		await _check_focus(scene, screen)
		screen.free()


func test_the_level_select_scrolls_to_the_next_level() -> void:
	Save.read()
	for file in LevelMap.files().slice(0, -1):
		Save.record(file, {"time": 50.0, "coins": 10, "gems": 1, "score": 500, "stars": 1})
	var screen: Control = load("res://scenes/level_select.tscn").instantiate()
	screen.anchor_right = 0.4
	tree.root.add_child(screen)
	await wait_for_focus()
	var card := tree.root.gui_get_focus_owner()
	check(screen.get_global_rect().encloses(card.get_global_rect()), "the card is in view: %s" % card.get_global_rect())
	screen.free()


func test_settings_open_from_the_title_and_close_again() -> void:
	var title: Node = load("res://scenes/title.tscn").instantiate()
	tree.root.add_child(title)
	await ticks(5)
	title.get_node("Ui/Menu/Settings").pressed.emit()
	await ticks(5)
	check(title.get_node("Ui/Settings").visible and not title.get_node("Ui/Menu").visible, "settings are open")
	await _check_focus("settings", title.get_node("Ui/Settings"))
	await _send_key(KEY_ESCAPE)
	check(title.get_node("Ui/Menu").visible and tree.root.gui_get_focus_owner().name == "Settings", "back in the menu, on Settings")
	title.free()


func test_the_pause_menu_can_be_used_with_the_keyboard() -> void:
	var level := await open_level("P...\n####")
	await _send_key(KEY_ESCAPE)
	check(tree.paused, "paused")
	await _check_focus("pause", level.get_node("PauseMenu/Panel"))
	await _send_key(KEY_ESCAPE)
	check(not tree.paused, "goes on")


func test_a_late_jump_does_not_press_a_button_of_the_result() -> void:
	var level := await open_level("P...\n####")
	level.get_node("ResultPanel").show_loss("Time's up!")
	check(tree.root.gui_get_focus_owner() == null, "no button has the focus yet")
	await wait_for_focus()
	check(tree.root.gui_get_focus_owner().name == "Retry", "then Retry has it")


func test_going_to_another_screen_ends_the_pause() -> void:
	tree.paused = true
	await Screens.go(Screens.LEVEL_SELECT)
	check(tree.current_scene.scene_file_path == Screens.LEVEL_SELECT and not tree.paused, "the level select is running")
	check(not Screens.is_busy and not tree.root.gui_disable_input, "and can be used")
	tree.unload_current_scene()


## Walks through the menu with the arrow keys and counts the controls that get the focus.
func _check_focus(menu: String, root: Node) -> void:
	var wanted := root.find_children("*", "Control", true, false).filter(
			func(control: Control) -> bool: return control.focus_mode == Control.FOCUS_ALL and control.is_visible_in_tree())
	var seen := {tree.root.gui_get_focus_owner(): true}
	for key in [KEY_DOWN, KEY_RIGHT, KEY_DOWN, KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN]:
		for i in 4:
			await _send_key(key)
			seen[tree.root.gui_get_focus_owner()] = true
	check(not seen.has(null), "%s: something always has the focus" % menu)
	for control: Control in wanted:
		check(seen.has(control), "%s: the focus never gets to %s" % [menu, control.name])


func _send_key(key: Key) -> void:
	for is_pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = is_pressed
		Input.parse_input_event(event)
		await tree.process_frame
