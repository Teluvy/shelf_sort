extends Node

const LevelDataScript = preload("res://resources/levels/level_data.gd")
const ProductsScript = preload("res://resources/products/products.gd")

var levels: Array = []

func _ready() -> void:
	_generate_levels()

func _generate_levels() -> void:
	levels.clear()
	# Level progression based on TZ
	# Levels 1-3: 12 products, 4 types, 1 layer
	# 4-7: 15, 5 types
	# 8-12: 18, 6 types
	# 13-16: 21, 7 types
	# 17-20: 24, 8 types
	
	var configs = [
		{"count": 12, "types": 4, "layers": 1}, # 1-3
		{"count": 12, "types": 4, "layers": 1},
		{"count": 12, "types": 4, "layers": 1},
		{"count": 15, "types": 5, "layers": 2}, # 4-7
		{"count": 15, "types": 5, "layers": 2},
		{"count": 15, "types": 5, "layers": 2},
		{"count": 15, "types": 5, "layers": 2},
		{"count": 18, "types": 6, "layers": 2}, # 8-12
		{"count": 18, "types": 6, "layers": 2},
		{"count": 18, "types": 6, "layers": 2},
		{"count": 18, "types": 6, "layers": 2},
		{"count": 18, "types": 6, "layers": 2},
		{"count": 21, "types": 7, "layers": 2}, # 13-16
		{"count": 21, "types": 7, "layers": 2},
		{"count": 21, "types": 7, "layers": 2},
		{"count": 21, "types": 7, "layers": 2},
		{"count": 24, "types": 8, "layers": 2}, # 17-20
		{"count": 24, "types": 8, "layers": 2},
		{"count": 24, "types": 8, "layers": 2},
		{"count": 24, "types": 8, "layers": 2},
	]
	
	var all_ids = ProductsScript.get_all_ids()
	
	for i in range(20):
		var cfg = configs[i]
		var type_count: int = cfg.types
		var total: int = cfg.count
		var selected_types = all_ids.slice(0, type_count)
		
		var products: Array[String] = []
		var per_type = total / type_count
		# Ensure multiple of 3
		per_type = (per_type / 3) * 3
		if per_type < 3:
			per_type = 3
		
		for t in selected_types:
			for j in range(per_type):
				products.append(t)
		
		# Pad or trim to exact multiple of 3 and close to total
		while products.size() % 3 != 0:
			products.append(selected_types[0])
		while products.size() > total + 3:
			products.pop_back()
		
		products.shuffle()
		
		var level = LevelDataScript.new(i + 1, products, 4)
		levels.append(level)

func get_level(level_num: int) -> LevelData:
	if level_num < 1 or level_num > levels.size():
		return levels[0] if levels.size() > 0 else null
	return levels[level_num - 1]

func get_max_levels() -> int:
	return levels.size()
