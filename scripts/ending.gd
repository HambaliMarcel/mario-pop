extends Node2D
## After the last level: the best results of all levels together.


func _ready() -> void:
	Sound.start_music()
	var total := {"time": 0.0, "coins": 0, "gems": 0, "score": 0, "stars": 0}
	var all_coins := 0
	var levels := LevelMap.files()
	for level in levels:
		all_coins += LevelMap.read(level).cells("o").size()
		var best: Dictionary = Save.results.get(level, {})
		for part: String in best:
			total[part] += Save.count_stars(best.stars) if part == "stars" else best[part]
	var table := $Ui/Panel/Rows/Table
	table.get_node("Time").text = Menu.time_text(total.time)
	table.get_node("Coins").text = "%d/%d" % [total.coins, all_coins]
	table.get_node("Gems").text = "%d/%d" % [total.gems, LevelMap.COUNTS["G"] * levels.size()]
	table.get_node("Stars").text = "%d/%d" % [total.stars, 3 * levels.size()]
	table.get_node("Score").text = str(total.score)
	$Ui/Panel/Rows/Title.pressed.connect(Screens.go.bind(Screens.TITLE))
	Menu.appear($Ui/Panel/Rows.get_children())
	$Ui/Panel/Rows/Title.grab_focus()
