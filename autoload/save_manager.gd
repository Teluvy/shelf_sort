extends Node

const SAVE_PATH = "user://savegame.cfg"

var current_level: int = 1
var max_unlocked_level: int = 1
var coins: int = 100
var sound_enabled: bool = true
var music_enabled: bool = true
var vibration_enabled: bool = true

func _ready() -> void:
	load_game()

func save_game() -> void:
	var config = ConfigFile.new()
	config.set_value("progress", "current_level", current_level)
	config.set_value("progress", "max_unlocked_level", max_unlocked_level)
	config.set_value("progress", "coins", coins)
	config.set_value("settings", "sound", sound_enabled)
	config.set_value("settings", "music", music_enabled)
	config.set_value("settings", "vibration", vibration_enabled)
	config.save(SAVE_PATH)

func load_game() -> void:
	var config = ConfigFile.new()
	var err = config.load(SAVE_PATH)
	if err != OK:
		# First launch defaults
		current_level = 1
		max_unlocked_level = 1
		coins = 100
		return
	current_level = config.get_value("progress", "current_level", 1)
	max_unlocked_level = config.get_value("progress", "max_unlocked_level", 1)
	coins = config.get_value("progress", "coins", 100)
	sound_enabled = config.get_value("settings", "sound", true)
	music_enabled = config.get_value("settings", "music", true)
	vibration_enabled = config.get_value("settings", "vibration", true)

func unlock_level(level: int) -> void:
	if level > max_unlocked_level:
		max_unlocked_level = level
	save_game()

func add_coins(amount: int) -> void:
	coins += amount
	save_game()

func spend_coins(amount: int) -> bool:
	if coins >= amount:
		coins -= amount
		save_game()
		return true
	return false
