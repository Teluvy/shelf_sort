class_name BoardManager
extends Control

signal product_selected(product: Product)
signal board_cleared
signal no_moves_left

const ProductScene = preload("res://scenes/game/product.tscn")

@export var columns: int = 5
@export var cell_size: float = 78.0
@export var spacing: float = 10.0
@export var layer_offset: float = 12.0

var products: Array[Product] = []
var level_data: LevelData

func setup(level: LevelData) -> void:
	level_data = level
	columns = maxi(level.columns, 3)
	clear_board()
	await get_tree().process_frame
	_spawn_products()
	_apply_blockers()
	_recalc_all_availability()

func clear_board() -> void:
	for child in get_children():
		child.queue_free()
	products.clear()

func _spawn_products() -> void:
	if level_data == null:
		return

	level_data.ensure_layers()
	var ids := level_data.product_ids
	var total := ids.size()
	if total == 0:
		return

	var cols := columns
	var rows := ceili(float(total) / float(cols))
	var area_w := size.x
	if area_w < 100.0:
		area_w = 700.0
	var start_x := maxf(4.0, (area_w - (cols * cell_size + (cols - 1) * spacing)) / 2.0)
	var start_y := 8.0

	# Полки под рядами
	for r in range(rows):
		var shelf := Panel.new()
		var shelf_style := StyleBoxFlat.new()
		shelf_style.bg_color = Color(0.72, 0.52, 0.32, 1.0)
		shelf_style.set_corner_radius_all(6)
		shelf_style.border_width_top = 3
		shelf_style.border_color = Color(0.85, 0.68, 0.45, 1.0)
		shelf.add_theme_stylebox_override("panel", shelf_style)
		shelf.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shelf.z_index = 0
		var shelf_w := cols * cell_size + (cols - 1) * spacing + 16.0
		shelf.position = Vector2(start_x - 8.0, start_y + r * (cell_size + spacing) + cell_size - 6.0)
		shelf.size = Vector2(shelf_w, 14.0)
		add_child(shelf)

	# Считаем глубину каждого товара внутри конкретной стопки.
	# Первый товар в координате — самый верхний, последующие лежат ниже.
	var stack_depths: Array[int] = []
	var stack_counts: Dictionary = {}
	for i in range(total):
		var cell: Vector2i = level_data.positions[i]
		var depth := int(stack_counts.get(cell, 0))
		stack_depths.append(depth)
		stack_counts[cell] = depth + 1

	for i in range(total):
		var cell: Vector2i = level_data.positions[i]
		var layer_val := int(level_data.layers[i])
		var depth := stack_depths[i]
		var product: Product = ProductScene.instantiate()
		add_child(product)
		product.setup(ids[i], false, cell, layer_val)

		# Нижние товары сдвинуты вправо-вниз, поэтому их края видны
		# из-под верхнего товара. Глубина важнее номера слоя: это также
		# корректно отображает несколько товаров на одном слое в стопке.
		var offset := float(depth) * layer_offset
		product.position = Vector2(
			start_x + cell.x * (cell_size + spacing) + offset,
			start_y + cell.y * (cell_size + spacing) + offset
		)
		product.custom_minimum_size = Vector2(cell_size, cell_size)
		product.size = Vector2(cell_size, cell_size)
		product.z_index = 100 - depth
		product.selected.connect(_on_product_selected)
		products.append(product)

	var max_depth := 0
	for depth in stack_depths:
		max_depth = maxi(max_depth, depth)
	custom_minimum_size.y = start_y + rows * (cell_size + spacing) + 20.0 + float(max_depth) * layer_offset

func _apply_blockers() -> void:
	if level_data == null:
		return
	for i in range(products.size()):
		var blocker_indices: Array = level_data.blockers_map[i]
		var blocker_nodes: Array = []
		for blocker_index in blocker_indices:
			var idx := int(blocker_index)
			if idx >= 0 and idx < products.size() and idx != i:
				blocker_nodes.append(products[idx])
		products[i].set_blockers(blocker_nodes)

func _recalc_all_availability() -> void:
	for product in products:
		if is_instance_valid(product) and not product.is_removed:
			product.recalc_availability()

func _on_product_selected(product: Product) -> void:
	if not is_instance_valid(product) or product.is_removed:
		return
	if product.is_locked or not product.is_available:
		return
	product_selected.emit(product)

func remove_product(product: Product) -> void:
	if not is_instance_valid(product) or product.is_removed:
		return
	product.mark_removed()
	products.erase(product)
	_recalc_all_availability()
	if get_remaining_count() == 0:
		board_cleared.emit()
	elif get_available_products().is_empty():
		no_moves_left.emit()

func get_available_products() -> Array[Product]:
	var result: Array[Product] = []
	for product in products:
		if is_instance_valid(product) and not product.is_removed and product.is_available and not product.is_locked:
			result.append(product)
	return result

func get_remaining_count() -> int:
	var count := 0
	for product in products:
		if is_instance_valid(product) and not product.is_removed:
			count += 1
	return count

func find_hint_group() -> Array[Product]:
	var counts: Dictionary = {}
	for product in get_available_products():
		if not counts.has(product.product_id):
			counts[product.product_id] = []
		counts[product.product_id].append(product)
	for type_id in counts:
		var matching: Array = counts[type_id]
		if matching.size() >= 2:
			var result: Array[Product] = []
			for i in range(mini(3, matching.size())):
				result.append(matching[i])
			return result
	return []
