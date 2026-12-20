extends Node

enum State { MENU, PLAYING, PAUSED, WIN, LOSE }

signal state_changed(new_state: State)
signal coins_changed(amount: int)
signal level_changed(level: int)

var state: State = State.MENU
var current_level_num: int = 1

func _ready() -> void:
	current_level_num = SaveManager.current_level

func set_state(new_state: State) -> void:
	state = new_state
	state_changed.emit(state)

func start_level(level_num: int = -1) -> void:
	if level_num > 0:
		current_level_num = level_num
	else:
		current_level_num = SaveManager.current_level
	# Не даём выйти за пределы
	var max_l = LevelManager.get_max_levels()
	if current_level_num < 1:
		current_level_num = 1
	if current_level_num > max_l:
		current_level_num = max_l
	SaveManager.current_level = current_level_num
	SaveManager.save_game()
	set_state(State.PLAYING)
	get_tree().change_scene_to_file("res://scenes/game/game.tscn")

func go_to_menu() -> void:
	set_state(State.MENU)
	get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn")

func on_level_won() -> void:
	set_state(State.WIN)
	EconomyManager.reward_for_level()
	var next = current_level_num + 1
	var max_l = LevelManager.get_max_levels()
	if next > max_l:
		next = max_l
	# ВАЖНО: обновляем и GameManager, и SaveManager
	current_level_num = next
	SaveManager.unlock_level(next)
	SaveManager.current_level = next
	SaveManager.save_game()
	coins_changed.emit(SaveManager.coins)
	level_changed.emit(current_level_num)

func on_level_lost() -> void:
	set_state(State.LOSE)

func restart_level() -> void:
	start_level(current_level_num)
