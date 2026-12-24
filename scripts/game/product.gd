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
var base_scale: float = 1.0

@onready var icon: TextureRect = $Icon
@onready var lock_overlay: ColorRect = $LockOverlay
@onready var shadow: ColorRect = $Shadow

func _ready() -> void:
	if shadow:
		shadow.visible = false
	gui_input.connect(_on_gui_input)
	mouse_filter = Control.MOUSE_FILTER_STOP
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
	if is_node_ready():
		_update_visuals()
	else:
		call_deferred("_update_visuals")

func set_display_size(sz: Vector2) -> void:
	custom_minimum_size = sz
	size = sz
	if shadow:
		shadow.offset_left = sz.x * 0.08
		shadow.offset_top = sz.y * 0.12
		shadow.offset_right = sz.x * 0.92
		shadow.offset_bottom = sz.y * 0.98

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
	if not is_node_ready():
		# try apply when ready
		return
	var tex := data.get_texture()
	if icon:
		if tex:
			icon.texture = tex
			icon.visible = true
		else:
			icon.visible = false
	if lock_overlay:
		lock_overlay.visible = is_locked
	if is_locked:
		modulate = Color(0.76, 0.74, 0.71, 1.0)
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
	tw.tween_property(self, "scale", Vector2(1.2, 1.2), 0.12)
	tw.tween_property(self, "modulate:a", 0.0, 0.22)
	tw.chain().tween_callback(func():
		if callback.is_valid():
			callback.call()
		queue_free()
	)
