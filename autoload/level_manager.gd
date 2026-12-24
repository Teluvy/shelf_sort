extends Node

const LevelDataScript = preload("res://resources/levels/level_data.gd")
const ShowcaseDataScript = preload("res://resources/levels/showcase_data.gd")
const ProductsScript = preload("res://resources/products/products.gd")

var levels: Array = []

## Layouts в unit-ячейках. Боковые колонки + центр как на референсе.
const LAYOUTS := {
	# 5 wide x 6 tall units
	"ref_small": [
		{"kind": "narrow", "pos": Vector2i(0, 0), "span": Vector2i(1, 2)},
		{"kind": "square", "pos": Vector2i(1, 0), "span": Vector2i(1, 1)},
		{"kind": "wide", "pos": Vector2i(2, 0), "span": Vector2i(2, 1)},
		{"kind": "square", "pos": Vector2i(4, 0), "span": Vector2i(1, 1)},
		{"kind": "narrow", "pos": Vector2i(5, 0), "span": Vector2i(1, 2)},
		{"kind": "square", "pos": Vector2i(1, 1), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(2, 1), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(3, 1), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(4, 1), "span": Vector2i(1, 1)},
		{"kind": "narrow", "pos": Vector2i(0, 2), "span": Vector2i(1, 2)},
		{"kind": "wide", "pos": Vector2i(1, 2), "span": Vector2i(2, 1)},
		{"kind": "wide", "pos": Vector2i(3, 2), "span": Vector2i(2, 1)},
		{"kind": "narrow", "pos": Vector2i(5, 2), "span": Vector2i(1, 2)},
		{"kind": "square", "pos": Vector2i(1, 3), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(2, 3), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(3, 3), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(4, 3), "span": Vector2i(1, 1)},
		{"kind": "wide", "pos": Vector2i(0, 4), "span": Vector2i(2, 1)},
		{"kind": "large", "pos": Vector2i(2, 4), "span": Vector2i(2, 2)},
		{"kind": "wide", "pos": Vector2i(4, 4), "span": Vector2i(2, 1)},
		{"kind": "square", "pos": Vector2i(0, 5), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(1, 5), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(4, 5), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(5, 5), "span": Vector2i(1, 1)},
	],
	"ref_medium": [
		{"kind": "narrow", "pos": Vector2i(0, 0), "span": Vector2i(1, 3)},
		{"kind": "square", "pos": Vector2i(1, 0), "span": Vector2i(1, 1)},
		{"kind": "wide", "pos": Vector2i(2, 0), "span": Vector2i(2, 1)},
		{"kind": "square", "pos": Vector2i(4, 0), "span": Vector2i(1, 1)},
		{"kind": "narrow", "pos": Vector2i(5, 0), "span": Vector2i(1, 3)},
		{"kind": "square", "pos": Vector2i(1, 1), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(2, 1), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(3, 1), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(4, 1), "span": Vector2i(1, 1)},
		{"kind": "wide", "pos": Vector2i(1, 2), "span": Vector2i(2, 1)},
		{"kind": "wide", "pos": Vector2i(3, 2), "span": Vector2i(2, 1)},
		{"kind": "narrow", "pos": Vector2i(0, 3), "span": Vector2i(1, 2)},
		{"kind": "square", "pos": Vector2i(1, 3), "span": Vector2i(1, 1)},
		{"kind": "large", "pos": Vector2i(2, 3), "span": Vector2i(2, 2)},
		{"kind": "square", "pos": Vector2i(4, 3), "span": Vector2i(1, 1)},
		{"kind": "narrow", "pos": Vector2i(5, 3), "span": Vector2i(1, 2)},
		{"kind": "wide", "pos": Vector2i(1, 4), "span": Vector2i(1, 1)},
		{"kind": "wide", "pos": Vector2i(4, 4), "span": Vector2i(1, 1)},
		{"kind": "wide", "pos": Vector2i(0, 5), "span": Vector2i(3, 1)},
		{"kind": "wide", "pos": Vector2i(3, 5), "span": Vector2i(3, 1)},
	],
	"ref_dense": [
		{"kind": "narrow", "pos": Vector2i(0, 0), "span": Vector2i(1, 2)},
		{"kind": "square", "pos": Vector2i(1, 0), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(2, 0), "span": Vector2i(1, 1)},
		{"kind": "wide", "pos": Vector2i(3, 0), "span": Vector2i(2, 1)},
		{"kind": "narrow", "pos": Vector2i(5, 0), "span": Vector2i(1, 2)},
		{"kind": "square", "pos": Vector2i(1, 1), "span": Vector2i(1, 1)},
		{"kind": "wide", "pos": Vector2i(2, 1), "span": Vector2i(2, 1)},
		{"kind": "square", "pos": Vector2i(4, 1), "span": Vector2i(1, 1)},
		{"kind": "narrow", "pos": Vector2i(0, 2), "span": Vector2i(1, 2)},
		{"kind": "wide", "pos": Vector2i(1, 2), "span": Vector2i(2, 1)},
		{"kind": "square", "pos": Vector2i(3, 2), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(4, 2), "span": Vector2i(1, 1)},
		{"kind": "narrow", "pos": Vector2i(5, 2), "span": Vector2i(1, 2)},
		{"kind": "square", "pos": Vector2i(1, 3), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(2, 3), "span": Vector2i(1, 1)},
		{"kind": "wide", "pos": Vector2i(3, 3), "span": Vector2i(2, 1)},
		{"kind": "tall", "pos": Vector2i(0, 4), "span": Vector2i(1, 2)},
		{"kind": "large", "pos": Vector2i(1, 4), "span": Vector2i(2, 2)},
		{"kind": "square", "pos": Vector2i(3, 4), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(4, 4), "span": Vector2i(1, 1)},
		{"kind": "tall", "pos": Vector2i(5, 4), "span": Vector2i(1, 2)},
		{"kind": "square", "pos": Vector2i(3, 5), "span": Vector2i(1, 1)},
		{"kind": "square", "pos": Vector2i(4, 5), "span": Vector2i(1, 1)},
	],
}

func _ready() -> void:
	_build_levels()

func _build_levels() -> void:
	levels.clear()
	var all_ids = ProductsScript.get_all_ids()
	levels.append(_compose(1, _pick(all_ids, 5), 15, "ref_small", 0.15, 0.0))
	levels.append(_compose(2, _pick(all_ids, 5), 18, "ref_small", 0.25, 0.0))
	levels.append(_compose(3, _pick(all_ids, 6), 21, "ref_small", 0.30, 0.0))
	levels.append(_compose(4, _pick(all_ids, 7), 24, "ref_medium", 0.35, 0.0))
	levels.append(_compose(5, _pick(all_ids, 7), 24, "ref_medium", 0.40, 0.0))
	levels.append(_compose(6, _pick(all_ids, 8), 27, "ref_medium", 0.42, 0.0))
	levels.append(_compose(7, _pick(all_ids, 8), 27, "ref_medium", 0.45, 0.0))
	levels.append(_compose(8, _pick(all_ids, 9), 30, "ref_dense", 0.48, 0.0))
	levels.append(_compose(9, _pick(all_ids, 9), 30, "ref_dense", 0.50, 0.0))
	levels.append(_compose(10, _pick(all_ids, 10), 33, "ref_dense", 0.52, 0.0))
	levels.append(_compose(11, _pick(all_ids, 10), 33, "ref_dense", 0.55, 0.0))
	levels.append(_compose(12, _pick(all_ids, 10), 36, "ref_dense", 0.55, 0.0))
	levels.append(_compose(13, _pick(all_ids, 11), 36, "ref_dense", 0.58, 0.0))
	levels.append(_compose(14, _pick(all_ids, 11), 36, "ref_dense", 0.58, 120.0))
	levels.append(_compose(15, _pick(all_ids, 12), 39, "ref_dense", 0.60, 0.0))
	levels.append(_compose(16, _pick(all_ids, 12), 39, "ref_dense", 0.60, 110.0))
	levels.append(_compose(17, _pick(all_ids, 13), 42, "ref_dense", 0.62, 0.0))
	levels.append(_compose(18, _pick(all_ids, 13), 42, "ref_dense", 0.65, 100.0))
	levels.append(_compose(19, _pick(all_ids, 14), 42, "ref_dense", 0.65, 0.0))
	levels.append(_compose(20, _pick(all_ids, 14), 45, "ref_dense", 0.68, 90.0))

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
	# Каждый тип появляется строго тройками. Число товаров уровня
	# округляем вниз до ближайшего числа, кратного трём.
	if types.is_empty():
		return []
	var triple_count := maxi(1, int(total / 3))
	var groups: Array[String] = []
	for i in range(triple_count):
		groups.append(types[i % types.size()])
	groups.shuffle()
	var products: Array[String] = []
	for id in groups:
		products.append(id)
		products.append(id)
		products.append(id)
	return products

func _capacity(kind: String, span: Vector2i) -> int:
	var area := maxi(1, span.x * span.y)
	match kind:
		"large":
			return area * 3
		"wide", "deep":
			return maxi(4, area * 3)
		"tall", "narrow":
			return maxi(3, area * 2 + 1)
		_:
			return maxi(3, area * 2 + 1)

func _compose(level_id: int, types: Array[String], total: int, layout_name: String, cover_ratio: float, time_limit: float) -> LevelData:
	var products := _build_multiples(types, total)
	products.shuffle()
	var layout: Array = LAYOUTS.get(layout_name, LAYOUTS["ref_small"])
	var showcases: Array = []
	var layers: Array[int] = []
	var blockers: Array = []
	var positions: Array[Vector2i] = []
	var product_ids: Array[String] = []
	var cursor := 0
	for si in range(layout.size()):
		if cursor >= products.size():
			break
		var cell: Dictionary = layout[si]
		var kind: String = str(cell.kind)
		var pos: Vector2i = cell.pos
		var span: Vector2i = cell.span
		var cap := _capacity(kind, span)
		var remaining := products.size() - cursor
		var left := layout.size() - si - 1
		var take := mini(cap, remaining)
		if left > 0:
			take = mini(take, maxi(2, remaining - left * 2))
		take = maxi(1, take)
		var slot_items: Array = []
		var start_idx := product_ids.size()
		for j in range(take):
			if cursor >= products.size():
				break
			var pid: String = products[cursor]
			cursor += 1
			product_ids.append(pid)
			var local_layer := 0
			if cover_ratio > 0.0 and j >= int(take * (1.0 - cover_ratio)):
				local_layer = 1
			if cover_ratio > 0.5 and j >= int(take * 0.8):
				local_layer = 2
			layers.append(local_layer)
			slot_items.append({"id": pid, "layer": local_layer, "slot": j, "global_index": start_idx + j})
			positions.append(pos)
		for j in range(slot_items.size()):
			var bl: Array = []
			var my_layer: int = int(slot_items[j].layer)
			if my_layer > 0:
				for k in range(slot_items.size()):
					if int(slot_items[k].layer) < my_layer:
						bl.append(int(slot_items[k].global_index))
				if bl.size() > 3:
					bl = bl.slice(0, 3)
			blockers.append(bl)
		var sc = ShowcaseDataScript.new(kind, pos, slot_items, Color(0.86, 0.70, 0.48), span)
		showcases.append(sc)
	while cursor < products.size():
		var pid2: String = products[cursor]
		cursor += 1
		var gidx := product_ids.size()
		product_ids.append(pid2)
		layers.append(0)
		positions.append(Vector2i(0, 0))
		blockers.append([])
		if showcases.size() > 0:
			showcases[showcases.size() - 1].slots.append({"id": pid2, "layer": 0, "slot": 99, "global_index": gidx})
	return LevelDataScript.new(level_id, product_ids, 6, layers, blockers, time_limit, positions, showcases)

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
