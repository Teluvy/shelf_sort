class_name BoardManager
extends Control

signal product_selected(product: Product)
signal board_cleared
signal no_moves_left

const ProductScene = preload("res://scenes/game/product.tscn")
const ShowcaseScene = preload("res://scenes/game/showcase.tscn")

@export var unit_size: float = 70.0
@export var gap: float = 0.0

var products: Array[Product] = []
var showcases: Array = []
var level_data: LevelData
var index_to_product: Dictionary = {}

func setup(level: LevelData) -> void:
	level_data = level
	clear_board()
	await get_tree().process_frame
	_build_shelf()
	_apply_blockers()
	_recalc_all_availability()

func clear_board() -> void:
	for p in products:
		if is_instance_valid(p):
			p.queue_free()
	products.clear()
	index_to_product.clear()
	showcases.clear()
	for child in get_children():
		child.queue_free()

func _build_shelf() -> void:
	if level_data == null:
		return
	level_data.ensure_layers()
	var sc_list: Array = level_data.showcases
	if sc_list.is_empty():
		return

	var area_w := size.x
	if area_w < 120.0:
		area_w = 720.0

	var max_c := 0
	var max_r := 0
	for sc in sc_list:
		var span: Vector2i = sc.grid_span if sc.grid_span else Vector2i(1, 1)
		max_c = maxi(max_c, sc.grid_pos.x + span.x - 1)
		max_r = maxi(max_r, sc.grid_pos.y + span.y - 1)
	var grid_w := max_c + 1
	var grid_h := max_r + 1

	var margin := 12.0
	var frame_pad := 12.0
	var available := area_w - margin * 2 - frame_pad * 2
	unit_size = clampf(available / float(grid_w), 52.0, 88.0)

	var content_w := grid_w * unit_size
	var content_h := grid_h * unit_size
	var shelf_w := content_w + frame_pad * 2
	var shelf_h := content_h + frame_pad * 2 + 8.0

	var shelf_root := Control.new()
	shelf_root.position = Vector2((area_w - shelf_w) * 0.5, 2.0)
	shelf_root.size = Vector2(shelf_w, shelf_h)
	shelf_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shelf_root)

	# Outer wood frame
	var frame := Panel.new()
	frame.size = Vector2(shelf_w, shelf_h)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fs := StyleBoxFlat.new()
	fs.bg_color = Color(0.80, 0.62, 0.40, 1.0)
	fs.set_corner_radius_all(8)
	fs.border_width_left = 5
	fs.border_width_top = 5
	fs.border_width_right = 5
	fs.border_width_bottom = 8
	fs.border_color = Color(0.62, 0.45, 0.26, 1.0)
	fs.shadow_size = 12
	fs.shadow_offset = Vector2(2, 6)
	fs.shadow_color = Color(0.25, 0.15, 0.05, 0.28)
	frame.add_theme_stylebox_override("panel", fs)
	shelf_root.add_child(frame)

	# Wall behind cells
	var wall := ColorRect.new()
	wall.position = Vector2(frame_pad - 1, frame_pad - 1)
	wall.size = Vector2(content_w + 2, content_h + 2)
	wall.color = Color(0.88, 0.72, 0.50, 1.0)
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shelf_root.add_child(wall)

	for sc_data in sc_list:
		var span: Vector2i = sc_data.grid_span if sc_data.grid_span else Vector2i(1, 1)
		var compartment: Showcase = ShowcaseScene.instantiate()
		shelf_root.add_child(compartment)
		compartment.setup(sc_data.kind, sc_data.accent, unit_size, span)
		compartment.position = Vector2(
			frame_pad + sc_data.grid_pos.x * unit_size,
			frame_pad + sc_data.grid_pos.y * unit_size
		)
		showcases.append(compartment)
		_fill_compartment(compartment, sc_data)

	custom_minimum_size.y = shelf_h + 12.0

func _fill_compartment(compartment: Showcase, sc_data) -> void:
	var slots: Array = sc_data.slots
	if slots.is_empty():
		return
	var n := slots.size()
	var span: Vector2i = sc_data.grid_span if sc_data.grid_span else Vector2i(1, 1)
	var kind: String = sc_data.kind

	var cols := 2
	var rows := 2
	match kind:
		"wide", "deep":
			cols = mini(n, maxi(3, span.x * 2 + 1))
			rows = ceili(float(n) / float(cols))
		"tall", "narrow":
			cols = 1 if n <= 4 else 2
			rows = ceili(float(n) / float(cols))
		"large":
			cols = mini(n, 3)
			rows = ceili(float(n) / float(cols))
		_:
			cols = mini(n, maxi(2, span.x + 1))
			rows = ceili(float(n) / float(cols))

	var inner := compartment.get_inner_rect()
	var pad := 4.0
	var usable_w := maxf(36.0, inner.size.x - pad * 2)
	var usable_h := maxf(36.0, inner.size.y - pad * 2)
	var slot_w := usable_w / float(cols)
	var slot_h := usable_h / float(maxi(1, rows))
	var base_item := minf(slot_w, slot_h) * 0.92
	base_item = clampf(base_item, 36.0, unit_size * 0.95)

	for i in range(n):
		var info = slots[i]
		var pid: String = str(info.get("id", "apple"))
		var layer_val: int = int(info.get("layer", 0))
		var gidx: int = int(info.get("global_index", products.size()))
		var col := i % cols
		var row := int(i / cols)

		var product: Product = ProductScene.instantiate()
		product.setup(pid, false, Vector2i(col, row), layer_val)

		# Individual size from texture aspect + layer
		var aspect := 1.0
		if product.data and product.data.get_texture():
			var tex: Texture2D = product.data.get_texture()
			if tex and tex.get_height() > 0:
				aspect = float(tex.get_width()) / float(tex.get_height())
		var scale_mul := 1.0 - layer_val * 0.08
		var h := base_item * scale_mul
		var w := h * aspect
		# Fit in slot
		if w > slot_w * 0.95:
			w = slot_w * 0.95
			h = w / maxf(0.4, aspect)
		if h > slot_h * 0.95:
			h = slot_h * 0.95
			w = h * aspect
		product.set_display_size(Vector2(w, h))

		var jitter := Vector2(((i * 19) % 9) - 4.0, ((i * 11) % 7) - 3.0) * 0.35
		var depth_off := Vector2(layer_val * 3.0, layer_val * 4.0)
		var local := Vector2(
			pad + col * slot_w + (slot_w - w) * 0.5,
			pad + row * slot_h + (slot_h - h) * 0.65
		) + depth_off + jitter

		compartment.add_product_node(product, local, layer_val)
		product.selected.connect(_on_product_selected)
		if layer_val > 0:
			product.modulate = Color(0.92, 0.90, 0.88, 1.0)
		products.append(product)
		index_to_product[gidx] = product

func _apply_blockers() -> void:
	if level_data == null:
		return
	for i in range(level_data.product_ids.size()):
		var product: Product = index_to_product.get(i, null)
		if product == null or not is_instance_valid(product):
			continue
		var blocker_indices: Array = []
		if i < level_data.blockers_map.size():
			blocker_indices = level_data.blockers_map[i]
		var blocker_nodes: Array = []
		for bi in blocker_indices:
			var bp: Product = index_to_product.get(int(bi), null)
			if bp != null and is_instance_valid(bp) and bp != product:
				blocker_nodes.append(bp)
		product.set_blockers(blocker_nodes)

func _recalc_all_availability() -> void:
	for p in products:
		if is_instance_valid(p) and not p.is_removed:
			p.recalc_availability()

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
	for p in products:
		if is_instance_valid(p) and not p.is_queued_for_deletion() and not p.is_removed and p.is_available and not p.is_locked:
			result.append(p)
	return result

func get_remaining_count() -> int:
	var c := 0
	for p in products:
		if is_instance_valid(p) and not p.is_queued_for_deletion() and not p.is_removed:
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
