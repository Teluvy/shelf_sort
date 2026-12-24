class_name Showcase
extends Control

## Деревянный отсек стеллажа.

var kind: String = "square"
var products: Array = []
var unit_size: float = 72.0
var grid_span: Vector2i = Vector2i(1, 1)

@onready var outer: Panel = $Outer
@onready var inner: Panel = $Outer/Inner
@onready var back: ColorRect = $Outer/Inner/Back
@onready var products_root: Control = $Outer/Inner/Products

var _outer_style: StyleBoxFlat
var _inner_style: StyleBoxFlat

func setup(p_kind: String, _accent: Color, cell: float = 72.0, span: Vector2i = Vector2i(1, 1)) -> void:
	kind = p_kind
	unit_size = cell
	grid_span = span
	_ensure_styles()
	_apply_size()
	_apply_wood_look()

func _ready() -> void:
	_ensure_styles()
	_apply_wood_look()

func _ensure_styles() -> void:
	if _outer_style == null:
		_outer_style = StyleBoxFlat.new()
		_outer_style.set_corner_radius_all(10)
		_outer_style.border_width_left = 3
		_outer_style.border_width_top = 3
		_outer_style.border_width_right = 3
		_outer_style.border_width_bottom = 4
		_outer_style.shadow_size = 5
		_outer_style.shadow_offset = Vector2(0, 3)
		_outer_style.shadow_color = Color(0.3, 0.18, 0.08, 0.2)
	if _inner_style == null:
		_inner_style = StyleBoxFlat.new()
		_inner_style.set_corner_radius_all(7)
	if outer:
		outer.add_theme_stylebox_override("panel", _outer_style)
	if inner:
		inner.add_theme_stylebox_override("panel", _inner_style)

func _apply_size() -> void:
	# span в unit-ячейках, почти без зазоров — как сплошной стеллаж
	var sz := Vector2(grid_span.x * unit_size, grid_span.y * unit_size)
	custom_minimum_size = sz
	size = sz
	if outer:
		outer.size = sz

func _apply_wood_look() -> void:
	_ensure_styles()
	_outer_style.bg_color = Color("#bd8652")       # рамка
	_outer_style.border_color = Color("#8e5c35")
	_inner_style.bg_color = Color("#f0d4a5")       # внутренняя
	if back:
		back.color = Color("#d8b47e")

func get_inner_rect() -> Rect2:
	var pad := 6.0
	return Rect2(Vector2(pad, pad), size - Vector2(pad * 2, pad * 2))

func add_product_node(product: Control, local_pos: Vector2, depth: int) -> void:
	if product.get_parent():
		product.get_parent().remove_child(product)
	var root = products_root if products_root else inner
	root.add_child(product)
	product.position = local_pos
	product.z_index = 40 - depth
	products.append(product)
