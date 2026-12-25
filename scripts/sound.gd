extends Node
## Music and sound effects. A pool of players keeps sounds from cutting each other off.

const POOL_SIZE := 10
const PITCH_CHANGE := 0.05
const FOLDER := "res://assets/game/audio/"

var _players: Array[AudioStreamPlayer] = []
var _music := AudioStreamPlayer.new()


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.bus = "Effects"
		add_child(player)
		_players.append(player)
	_music.stream = load(FOLDER + "bgm_platformer.ogg")
	_music.bus = "Music"
	_music.process_mode = PROCESS_MODE_PAUSABLE
	add_child(_music)


func play(effect: String, pitch := 1.0) -> void:
	for player in _players:
		if not player.playing:
			player.stream = load(FOLDER + "sfx_%s.wav" % effect)
			player.pitch_scale = pitch * randf_range(1.0 - PITCH_CHANGE, 1.0 + PITCH_CHANGE)
			player.play()
			return


func start_music() -> void:
	if not _music.playing:
		_music.play()


func stop_music() -> void:
	_music.stop()
