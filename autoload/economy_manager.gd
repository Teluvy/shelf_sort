extends Node

const REWARD_LEVEL = 20
const COST_HINT = 50
const COST_UNDO = 30
const COST_SHUFFLE = 75

func get_level_reward() -> int:
	return REWARD_LEVEL

func can_afford_hint() -> bool:
	return SaveManager.coins >= COST_HINT

func buy_hint() -> bool:
	return SaveManager.spend_coins(COST_HINT)

func can_afford_undo() -> bool:
	return SaveManager.coins >= COST_UNDO

func buy_undo() -> bool:
	return SaveManager.spend_coins(COST_UNDO)

func reward_for_level() -> void:
	SaveManager.add_coins(REWARD_LEVEL)
