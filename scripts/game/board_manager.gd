class_name BoardManager
extends Control

signal product_selected(product: Product)
signal board_cleared
signal no_moves_left

const ProductScene = preload("res://scenes/game/product.tscn")

@export var columns: int = 5
@export var cell_size: float = 78.0
@export var spacing: float = 10.0
@export var layer_offset: float = 10.0

var products: Array[Product] = []
var level_data: LevelData

func setup(level: LevelData) -> void:
	level_data = level
	columns = maxi(level.columns, 3)
	clear_board()
	# Ждём один кадр, чтобы Control получил реальный size от layout
	await get_tree().process_frame
	_spawn_products()
	_apply_blockers()
	_recalc_all_availability()

func clear_board() -> void:
	for p in products:
		if is_instance_valid(p):
			p.queue_free()
	products.clear()
	for child in get_children():
		child.queue_free()

func _spawn_products() -> void:
	if level_data == null:
		return

	level_data.ensure_layers()
	var ids = level_data.product_ids
	var total = ids.size()
	if total == 0:
		return
	var cols = columns
	var rows = ceili(float(total) / float(cols))

	var area_w = size.x
	if area_w < 100:
		area_w = 700.0  # fallback
	var start_x = (area_w - (cols * cell_size + (cols - 1) * spacing)) / 2.0
	if start_x < 4:
		start_x = 4
	var start_y = 8.0

	for i in range(total):
		var col = i % cols
		var row = i / cols
		var layer_val: int = 0
		if i < level_data.layers.size():
			layer_val = int(level_data.layers[i])

		var product: Product = ProductScene.instantiate()
		add_child(product)
		product.setup(ids[i], false, Vector2i(col, row), layer_val)

		# Нижние слои чуть смещены и меньше по z
		var ox = layer_val * layer_offset
		var oy = layer_val * layer_offset
		product.position = Vector2(
			start_x + col * (cell_size + spacing) + ox,
			start_y + row * (cell_size + spacing) + oy
		)
		product.custom_minimum_size = Vector2(cell_size, cell_size)
		product.size = Vector2(cell_size, cell_size)
		# Верхний слой поверх
		product.z_index = 10 - layer_val
		product.selected.connect(_on_product_selected)
		products.append(product)

	custom_minimum_size.y = start_y + rows * (cell_size + spacing) + 20 + layer_offset * 3

func _apply_blockers() -> void:
	if level_data == null:
		return
	for i in range(products.size()):
		var blocker_indices: Array = []
		if i < level_data.blockers_map.size():
			blocker_indices = level_data.blockers_map[i]
		var blocker_nodes: Array = []
		for bi in blocker_indices:
			var idx := int(bi)
			if idx >= 0 and idx < products.size() and idx != i:
				blocker_nodes.append(products[idx])
		products[i].set_blockers(blocker_nodes)

func _recalc_all_availability() -> void:
	for p in products:
		if is_instance_valid(p) and not p.is_queued_for_deletion():
			p.recalc_availability()

func _on_product_selected(product: Product) -> void:
	if not is_instance_valid(product):
		return
	if product.is_locked or not product.is_available:
		return
	product_selected.emit(product)

func remove_product(product: Product) -> void:
	if product in products:
		products.erase(product)
	_recalc_all_availability()
	if get_remaining_count() == 0:
		board_cleared.emit()
	elif get_available_products().is_empty():
		no_moves_left.emit()

func get_available_products() -> Array[Product]:
	var result: Array[Product] = []
	for p in products:
		if is_instance_valid(p) and not p.is_queued_for_deletion() and p.is_available and not p.is_locked:
			result.append(p)
	return result

func get_remaining_count() -> int:
	var c = 0
	for p in products:
		if is_instance_valid(p) and not p.is_queued_for_deletion():
			c += 1
	return c

func find_hint_group() -> Array[Product]:
	var counts: Dictionary = {}
	var available = get_available_products()
	for p in available:
		if not counts.has(p.product_id):
			counts[p.product_id] = []
		counts[p.product_id].append(p)

	var best: Array[Product] = []
	for type_id in counts:
		var list: Array = counts[type_id]
		if list.size() >= 2:
			var slice: Array[Product] = []
			for i in range(mini(3, list.size())):
				slice.append(list[i])
			return slice
		if best.is_empty() and list.size() >= 1:
			best = [list[0]]
	return best
