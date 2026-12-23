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

## cover_ratio: доля товаров, которые должны находиться под другими товарами.
## Товары с одинаковой координатой образуют настоящую визуальную стопку.
func _make_level(
	level_id: int,
	types: Array[String],
	total: int,
	cols: int,
	cover_ratio: float,
	time_limit: float
) -> LevelData:
	var product_ids := _build_multiples(types, total)
	product_ids.shuffle()
	var count := product_ids.size()

	var layers: Array[int] = []
	var positions: Array[Vector2i] = []
	var blockers_map: Array = []
	for i in range(count):
		layers.append(0)
		positions.append(Vector2i(i % cols, int(i / cols)))
		blockers_map.append([])

	if cover_ratio <= 0.0 or count <= 0:
		return LevelDataScript.new(level_id, product_ids, cols, layers, blockers_map, time_limit, positions)

	# Число независимых верхних стопок. Остальные товары будут уложены
	# под ними по тем же координатам, а не в соседние клетки сетки.
	var top_count := int(float(count) * (1.0 - cover_ratio))
	top_count = clampi(top_count, mini(6, count), maxi(1, count - 1))

	# Для каждой координаты запоминаем последний (самый верхний на данный
	# момент) товар. Следующий товар в этой стопке будет заблокирован им.
	var last_at_cell: Dictionary = {}
	for i in range(top_count):
		last_at_cell[positions[i]] = i

	var deep_start := count
	if level_id >= 13 and count > 24:
		deep_start = clampi(int(float(count) * 0.78), top_count + 1, count)

	# Второй слой. Товары распределяются под верхними стопками циклически.
	for i in range(top_count, deep_start):
		var anchor_index := (i - top_count) % top_count
		var cell: Vector2i = positions[anchor_index]
		positions[i] = cell
		layers[i] = 1
		var previous_index: int = int(last_at_cell[cell])
		blockers_map[i] = [previous_index]
		last_at_cell[cell] = i

	# Третий слой. Он продолжает ту же стопку и открывается только после
	# удаления непосредственно лежащего над ним товара второго слоя.
	if deep_start < count:
		var middle_count := deep_start - top_count
		for i in range(deep_start, count):
			var middle_index := top_count + ((i - deep_start) % middle_count)
			var cell: Vector2i = positions[middle_index]
			positions[i] = cell
			layers[i] = 2
			var previous_index: int = int(last_at_cell[cell])
			blockers_map[i] = [previous_index]
			last_at_cell[cell] = i

	return LevelDataScript.new(level_id, product_ids, cols, layers, blockers_map, time_limit, positions)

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
