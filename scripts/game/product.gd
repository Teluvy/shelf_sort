class_name Product
extends Control

const ProductsClass = preload("res://resources/products/products.gd")

signal selected(product: Product)

var product_id: String = ""
var data: ProductData
var is_locked: bool = false
var grid_pos: Vector2i = Vector2i.ZERO
var layer: int = 0
var blockers: Array = []
var is_available: bool = true
var is_removed: bool = false

@onready var panel: Panel = $Panel
@onready var label: Label = $Panel/Label
@onready var lock_overlay: ColorRect = $Panel/LockOverlay

var _style: StyleBoxFlat

func _ensure_style() -> void:
	if _style != null:
		return
	_style = StyleBoxFlat.new()
	_style.set_corner_radius_all(16)
	_style.shadow_size = 5
	_style.shadow_offset = Vector2(2, 3)
	_style.shadow_color = Color(0.0, 0.0, 0.0, 0.32)
	_style.border_width_left = 3
	_style.border_width_top = 3
	_style.border_width_right = 3
	_style.border_width_bottom = 3
	_style.border_color = Color(0.2, 0.2, 0.2, 0.4)
	if is_node_ready() and panel != null:
		panel.add_theme_stylebox_override("panel", _style)

func _ready() -> void:
	_ensure_style()
	if panel:
		panel.add_theme_stylebox_override("panel", _style)
	gui_input.connect(_on_gui_input)
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(80, 80)
	if data != null:
		_update_visuals()

func setup(id: String, locked: bool = false, pos: Vector2i = Vector2i.ZERO, p_layer: int = 0) -> void:
	product_id = id
	data = ProductsClass.get_product(id)
	is_locked = locked
	is_available = not locked
	grid_pos = pos
	layer = p_layer
	blockers.clear()
	is_removed = false
	_update_visuals()

func set_blockers(list: Array) -> void:
	blockers = list
	recalc_availability()

func recalc_availability() -> void:
	var blocked := false
	for b in blockers:
		if is_instance_valid(b) and not b.is_removed and not b.is_queued_for_deletion():
			blocked = true
			break
	is_locked = blocked
	is_available = not blocked
	_update_visuals()

func _update_visuals() -> void:
	if data == null:
		return
	_ensure_style()
	_style.bg_color = data.color
	if not is_node_ready():
		return
	if label:
		label.text = data.emoji
		label.add_theme_font_size_override("font_size", 36)
	if lock_overlay:
		lock_overlay.visible = is_locked
		# Более заметная затемнённость + иконка замка через цвет
		if is_locked:
			lock_overlay.color = Color(0.05, 0.05, 0.1, 0.55)
	if is_locked:
		modulate = Color(0.55, 0.55, 0.6, 1.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		modulate = Color.WHITE
		mouse_filter = Control.MOUSE_FILTER_STOP

func mark_removed() -> void:
	is_removed = true
	is_available = false
	is_locked = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func unlock() -> void:
	is_locked = false
	is_available = true
	_update_visuals()

func _on_gui_input(event: InputEvent) -> void:
	if is_locked or not is_available:
		return
	if event is InputEventScreenTouch and event.pressed:
		_press_effect()
		selected.emit(self)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_press_effect()
		selected.emit(self)

func _press_effect() -> void:
	var tw = create_tween()
	tw.tween_property(self, "scale", Vector2(1.15, 1.15), 0.08)
	tw.tween_property(self, "scale", Vector2(1.0, 1.0), 0.08)

func play_match_animation(callback: Callable = Callable()) -> void:
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.3, 1.3), 0.15)
	tw.tween_property(self, "modulate:a", 0.0, 0.25)
	tw.chain().tween_callback(func():
		if callback.is_valid():
			callback.call()
		queue_free()
	)
