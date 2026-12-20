extends Node

const LevelDataScript = preload("res://resources/levels/level_data.gd")
const ProductsScript = preload("res://resources/products/products.gd")

var levels: Array = []

func _ready() -> void:
	_build_levels()

func _build_levels() -> void:
	levels.clear()
	var all_ids = ProductsScript.get_all_ids()

	# 1 — обучение, всё открыто
	levels.append(_make_level(1, _pick(all_ids, 5), 15, 5, 0.0, 0.0))
	# 2 — уже небольшое перекрытие
	levels.append(_make_level(2, _pick(all_ids, 5), 15, 5, 0.30, 0.0))
	# 3 — чуть больше
	levels.append(_make_level(3, _pick(all_ids, 6), 18, 5, 0.35, 0.0))

	# 4–7
	levels.append(_make_level(4, _pick(all_ids, 7), 21, 5, 0.40, 0.0))
	levels.append(_make_level(5, _pick(all_ids, 7), 21, 5, 0.45, 0.0))
	levels.append(_make_level(6, _pick(all_ids, 8), 24, 5, 0.45, 0.0))
	levels.append(_make_level(7, _pick(all_ids, 8), 24, 5, 0.50, 0.0))

	# 8–12
	levels.append(_make_level(8, _pick(all_ids, 8), 27, 5, 0.50, 0.0))
	levels.append(_make_level(9, _pick(all_ids, 9), 27, 5, 0.55, 0.0))
	levels.append(_make_level(10, _pick(all_ids, 9), 30, 5, 0.55, 0.0))
	levels.append(_make_level(11, _pick(all_ids, 10), 30, 5, 0.55, 0.0))
	levels.append(_make_level(12, _pick(all_ids, 10), 30, 6, 0.60, 0.0))

	# 13–20
	levels.append(_make_level(13, _pick(all_ids, 10), 33, 6, 0.55, 0.0))
	levels.append(_make_level(14, _pick(all_ids, 11), 33, 6, 0.60, 120.0))
	levels.append(_make_level(15, _pick(all_ids, 11), 36, 6, 0.60, 0.0))
	levels.append(_make_level(16, _pick(all_ids, 12), 36, 6, 0.60, 110.0))
	levels.append(_make_level(17, _pick(all_ids, 12), 39, 6, 0.65, 0.0))
	levels.append(_make_level(18, _pick(all_ids, 13), 39, 6, 0.65, 100.0))
	levels.append(_make_level(19, _pick(all_ids, 14), 42, 6, 0.65, 0.0))
	levels.append(_make_level(20, _pick(all_ids, 14), 42, 6, 0.70, 90.0))

func _pick(all: Array[String], count: int) -> Array[String]:
	var copy: Array[String] = []
	for id in all:
		copy.append(id)
	copy.shuffle()
	var result: Array[String] = []
	for i in range(mini(count, copy.size())):
		result.append(copy[i])
	return result

func _build_multiples(types: Array[String], total: int) -> Array[String]:
	if types.is_empty():
		return []
	var products: Array[String] = []
	var per_type = total / types.size()
	per_type = (per_type / 3) * 3
	if per_type < 3:
		per_type = 3
	for t in types:
		for j in range(per_type):
			products.append(t)
	# Добиваем до total, кратно 3
	var guard = 0
	while products.size() < total and guard < 100:
		products.append(types[products.size() % types.size()])
		guard += 1
	while products.size() % 3 != 0:
		products.append(types[0])
	# Если сильно больше — убираем тройками
	while products.size() > total + 2:
		products.pop_back()
		if products.size() % 3 != 0:
			products.pop_back()
			products.pop_back()
		else:
			break
	return products

## cover_ratio: доля товаров на нижних слоях (0 = всё открыто)
func _make_level(
	level_id: int,
	types: Array[String],
	total: int,
	cols: int,
	cover_ratio: float,
	time_limit: float
) -> LevelData:
	var products := _build_multiples(types, total)
	products.shuffle()
	var n = products.size()
	var rows = ceili(float(n) / float(cols))

	var layers: Array[int] = []
	var blockers_map: Array = []
	for i in range(n):
		layers.append(0)
		blockers_map.append([])

	if cover_ratio <= 0.0:
		return LevelDataScript.new(level_id, products, cols, layers, blockers_map, time_limit)

	# Раскладываем товары по сетке, часть клеток получает 2–3 товара (стек)
	# Индексы 0..n-1 соответствуют позициям; для стека используем одни и те же (col,row)
	# Алгоритм: выбираем cover_ratio клеток, на которые кладём «нижний» товар,
	# а «верхний» (из top) его блокирует.

	var top_count = int(n * (1.0 - cover_ratio))
	top_count = clampi(top_count, 6, n - 3)

	# Товары с индексом >= top_count — нижний слой
	for i in range(top_count, n):
		layers[i] = 1

	# Блокируем: каждый нижний товар блокируется 1–2 верхними,
	# которые стоят на той же или соседней клетке по индексу сетки
	for i in range(top_count, n):
		var my_col = i % cols
		var my_row = i / cols
		var candidates: Array[int] = []
		for j in range(top_count):
			var jc = j % cols
			var jr = j / cols
			# Тот же столбец/ряд или сосед — более «логичное» перекрытие
			if abs(jc - my_col) <= 1 and abs(jr - my_row) <= 1:
				candidates.append(j)
		# Если рядом никого — берём любых из верхних
		if candidates.is_empty():
			for j in range(top_count):
				candidates.append(j)
		candidates.shuffle()
		var num_b = 1
		if level_id >= 8 and (i % 2 == 0):
			num_b = 2
		if level_id >= 13 and (i % 3 == 0):
			num_b = mini(3, candidates.size())
		num_b = mini(num_b, candidates.size())
		var bl: Array = []
		for k in range(num_b):
			bl.append(candidates[k])
		blockers_map[i] = bl

	# С уровня 13 — третий слой
	if level_id >= 13 and n > 24:
		var deep_start = int(n * 0.78)
		for i in range(deep_start, n):
			layers[i] = 2
			var deep_bl: Array = []
			# Блокируется товарами layer 1
			var mid: Array[int] = []
			for j in range(top_count, deep_start):
				mid.append(j)
			mid.shuffle()
			for k in range(mini(2, mid.size())):
				deep_bl.append(mid[k])
			# + один верхний
			if top_count > 0:
				deep_bl.append(randi() % top_count)
			blockers_map[i] = deep_bl

	return LevelDataScript.new(level_id, products, cols, layers, blockers_map, time_limit)

func get_level(level_num: int) -> LevelData:
	if levels.is_empty():
		_build_levels()
	if level_num < 1 or level_num > levels.size():
		return levels[0] if levels.size() > 0 else null
	return levels[level_num - 1]

func get_max_levels() -> int:
	if levels.is_empty():
		_build_levels()
	return levels.size()
