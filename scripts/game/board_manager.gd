class_name BoardManager
extends Control

signal product_selected(product: Product)
signal board_cleared

const ProductScene = preload("res://scenes/game/product.tscn")
const ProductsScript = preload("res://resources/products/products.gd")

@export var columns: int = 4
@export var cell_size: float = 90.0
@export var spacing: float = 12.0

var products: Array[Product] = []
var level_data: LevelData

func setup(level: LevelData) -> void:
	level_data = level
	columns = level.columns
	clear_board()
	_spawn_products()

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
	
	var ids = level_data.product_ids.duplicate()
	var total = ids.size()
	var cols = columns
	var rows = ceili(float(total) / cols)
	
	# Simple 2-layer logic for levels > 3: top half of products cover bottom half conceptually
	# We place all in a grid. For layer 2: some products are "under" and locked until neighbors removed.
	# Simple approach for MVP: random subset start locked, unlock when enough are removed nearby.
	# Even simpler: first N products are top layer (unlocked), rest locked until top removed.
	
	var unlocked_count = total
	if level_data.level_id >= 4:
		unlocked_count = int(total * 0.55)
	
	var start_x = (size.x - (cols * cell_size + (cols - 1) * spacing)) / 2.0
	if start_x < 10:
		start_x = 10
	var start_y = 20.0
	
	for i in range(total):
		var col = i % cols
		var row = i / cols
		var is_locked = i >= unlocked_count
		
		var product: Product = ProductScene.instantiate()
		add_child(product)
		product.setup(ids[i], is_locked, Vector2i(col, row), 0 if not is_locked else 1)
		product.position = Vector2(
			start_x + col * (cell_size + spacing),
			start_y + row * (cell_size + spacing)
		)
		product.custom_minimum_size = Vector2(cell_size, cell_size)
		product.size = Vector2(cell_size, cell_size)
		product.selected.connect(_on_product_selected)
		products.append(product)
	
	custom_minimum_size.y = start_y + rows * (cell_size + spacing) + 20

func _on_product_selected(product: Product) -> void:
	if product.is_locked:
		return
	product_selected.emit(product)

func remove_product(product: Product) -> void:
	if product in products:
		products.erase(product)
	# Unlock products that might have been covered
	_check_unlocks()
	if products.is_empty():
		board_cleared.emit()

func _check_unlocks() -> void:
	# Simple unlock: if less than half remain locked, unlock all remaining locked
	var locked = products.filter(func(p): return p.is_locked)
	if locked.size() > 0 and products.size() <= locked.size() + 2:
		for p in locked:
			p.unlock()

func get_available_products() -> Array[Product]:
	var result: Array[Product] = []
	for p in products:
		if is_instance_valid(p) and not p.is_locked:
			result.append(p)
	return result

func get_product_count_by_type(type_id: String) -> int:
	var count = 0
	for p in products:
		if is_instance_valid(p) and p.product_id == type_id and not p.is_locked:
			count += 1
	return count

func find_hint_group() -> Array[Product]:
	# Find a type that has at least 1 available and we can potentially make a triple
	var counts: Dictionary = {}
	var available = get_available_products()
	for p in available:
		if not counts.has(p.product_id):
			counts[p.product_id] = []
		counts[p.product_id].append(p)
	
	for type_id in counts:
		var list: Array = counts[type_id]
		if list.size() >= 1:
			# Prefer types with 2 or 3 available
			if list.size() >= 2:
				return list.slice(0, mini(3, list.size()))
	
	# Fallback any available
	if available.size() > 0:
		return [available[0]]
	return []
