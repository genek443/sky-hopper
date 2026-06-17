extends Node

const HIGH_SCORE_KEY = "high_score"
const PLAYER_NAME_KEY = "player_name"

var high_score: int = 0
var player_name: String = ""

func _ready() -> void:
	high_score = load_high_score()
	player_name = load_player_name()

func save_score(score: int) -> void:
	if score > high_score:
		high_score = score
		var config = ConfigFile.new()
		config.set_value("game", HIGH_SCORE_KEY, score)
		config.save("user://save.cfg")

func load_high_score() -> int:
	var config = ConfigFile.new()
	if config.load("user://save.cfg") == OK:
		return config.get_value("game", HIGH_SCORE_KEY, 0)
	return 0

func save_player_name(name: String) -> void:
	player_name = name
	var config = ConfigFile.new()
	config.load("user://save.cfg")
	config.set_value("game", PLAYER_NAME_KEY, name)
	config.save("user://save.cfg")

func load_player_name() -> String:
	var config = ConfigFile.new()
	if config.load("user://save.cfg") == OK:
		return config.get_value("game", PLAYER_NAME_KEY, "")
	return ""
