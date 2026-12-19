class_name LevelData
extends Resource

@export var level_id: int = 1
@export var product_ids: Array[String] = []  # flat list, multiples of 3
@export var layers: Array = []  # Array of Arrays of product indices or ids for multi-layer
@export var columns: int = 4
@export var rows: int = 4

# Simple representation: list of product type ids. Layout is generated.
# For layers we use a simple approach: some products start locked (covered).

func _init(p_id: int = 1, p_products: Array[String] = [], p_cols: int = 4) -> void:
	level_id = p_id
	product_ids = p_products
	columns = p_cols
	rows = ceili(float(product_ids.size()) / columns)
