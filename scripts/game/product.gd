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
@onready var icon: TextureRect = $Panel/Icon
@onready var label: Label = $Panel/Label
@onready var lock_overlay: ColorRect = $Panel/LockOverlay

var _style: StyleBoxFlat

func _ensure_style() -> void:
	if _style != null:
		return
	_style = StyleBoxFlat.new()
	_style.set_corner_radius_all(18)
	_style.shadow_size = 6
	_style.shadow_offset = Vector2(2, 4)
	_style.shadow_color = Color(0.0, 0.0, 0.0, 0.28)
	_style.border_width_left = 2
	_style.border_width_top = 2
	_style.border_width_right = 2
	_style.border_width_bottom = 2
	_style.border_color = Color(1, 1, 1, 0.55)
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
	_update_visuals()

func set_blockers(list: Array) -> void:
	blockers = list
	recalc_availability()

func recalc_availability() -> void:
	if is_removed:
		return
	var blocked := false
	for b in blockers:
		if is_instance_valid(b) and not b.is_queued_for_deletion():
			if b is Product and b.is_removed:
				continue
			blocked = true
			break
	is_locked = blocked
	is_available = not blocked
	_update_visuals()

func _update_visuals() -> void:
	if data == null:
		return
	_ensure_style()
	# Светлая карточка + цветной акцент рамки
	_style.bg_color = Color(1, 1, 1, 0.95)
	_style.border_color = data.color.lightened(0.15)
	if not is_node_ready():
		return
	var tex := data.get_texture()
	if icon:
		if tex:
			icon.texture = tex
			icon.visible = true
			if label:
				label.visible = false
		else:
			icon.visible = false
			if label:
				label.visible = true
				label.text = data.emoji
				label.add_theme_font_size_override("font_size", 36)
	if lock_overlay:
		lock_overlay.visible = is_locked
		lock_overlay.color = Color(0.05, 0.08, 0.12, 0.52)
	if is_locked:
		modulate = Color(0.7, 0.72, 0.78, 1.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_style.shadow_size = 2
	else:
		modulate = Color.WHITE
		mouse_filter = Control.MOUSE_FILTER_STOP
		_style.shadow_size = 6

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
	if is_locked or not is_available or is_removed:
		return
	if event is InputEventScreenTouch and event.pressed:
		_press_effect()
		selected.emit(self)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_press_effect()
		selected.emit(self)

func _press_effect() -> void:
	var tw = create_tween()
	tw.tween_property(self, "scale", Vector2(1.12, 1.12), 0.07)
	tw.tween_property(self, "scale", Vector2(1.0, 1.0), 0.07)

func play_match_animation(callback: Callable = Callable()) -> void:
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.25, 1.25), 0.12)
	tw.tween_property(self, "modulate:a", 0.0, 0.22)
	tw.chain().tween_callback(func():
		if callback.is_valid():
			callback.call()
		queue_free()
	)
