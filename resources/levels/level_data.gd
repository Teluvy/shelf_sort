class_name LevelData
extends Resource

@export var level_id: int = 1
@export var product_ids: Array[String] = []
@export var layers: Array[int] = []
@export var positions: Array[Vector2i] = []
@export var blockers_map: Array = []
@export var columns: int = 4
@export var rows: int = 4
@export var time_limit: float = 0.0
## Список ShowcaseData
@export var showcases: Array = []

func _init(
	p_id: int = 1,
	p_products: Array = [],
	p_cols: int = 4,
	p_layers: Array = [],
	p_blockers: Array = [],
	p_time: float = 0.0,
	p_positions: Array = [],
	p_showcases: Array = []
) -> void:
	level_id = p_id
	product_ids.clear()
	for x in p_products:
		product_ids.append(str(x))
	columns = p_cols
	rows = ceili(float(maxi(1, product_ids.size())) / float(maxi(1, columns)))
	layers.clear()
	for x in p_layers:
		layers.append(int(x))
	positions.clear()
	for p in p_positions:
		positions.append(Vector2i(p))
	blockers_map = p_blockers.duplicate(true)
	time_limit = p_time
	showcases = p_showcases.duplicate(true)
	ensure_layers()

func ensure_layers() -> void:
	while layers.size() < product_ids.size():
		layers.append(0)
	while positions.size() < product_ids.size():
		var index := positions.size()
		positions.append(Vector2i(index % maxi(1, columns), int(index / maxi(1, columns))))
	while blockers_map.size() < product_ids.size():
		blockers_map.append([])
