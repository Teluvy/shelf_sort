class_name TrayManager
extends Control

signal match_made(product_id: String)
signal tray_full
signal product_added

const MAX_SLOTS = 7
const ProductScene = preload("res://scenes/game/product.tscn")

@onready var slots_container: HBoxContainer = $SlotsContainer

var slots: Array[Product] = []
var history: Array = []  # list of product_id strings

func _ready() -> void:
	for i in range(MAX_SLOTS):
		var slot = Panel.new()
		slot.custom_minimum_size = Vector2(78, 78)
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.97, 0.98, 1.0, 1.0)
		style.set_corner_radius_all(16)
		style.border_width_left = 3
		style.border_width_top = 3
		style.border_width_right = 3
		style.border_width_bottom = 3
		style.border_color = Color(0.35, 0.5, 0.7, 0.85)
		style.shadow_size = 4
		style.shadow_offset = Vector2(0, 2)
		style.shadow_color = Color(0, 0, 0, 0.18)
		slot.add_theme_stylebox_override("panel", style)
		slots_container.add_child(slot)

func can_add() -> bool:
	_prune_invalid_slots()
	return slots.size() < MAX_SLOTS

func add_by_id(product_id: String) -> bool:
	if not can_add():
		return false

	var tray_product: Product = ProductScene.instantiate()
	tray_product.custom_minimum_size = Vector2(66, 66)
	tray_product.size = Vector2(66, 66)
	tray_product.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var slot_idx = slots.size()
	if slot_idx < slots_container.get_child_count():
		var slot_node = slots_container.get_child(slot_idx)
		for c in slot_node.get_children():
			c.queue_free()
		slot_node.add_child(tray_product)
		tray_product.position = Vector2(3, 3)

	tray_product.setup(product_id, false)

	slots.append(tray_product)
	history.append(product_id)

	product_added.emit()
	_check_matches()
	return true

func _prune_invalid_slots() -> void:
	var valid: Array[Product] = []
	for p in slots:
		if is_instance_valid(p) and not p.is_queued_for_deletion():
			valid.append(p)
	slots = valid

func _check_matches() -> void:
	_prune_invalid_slots()
	var counts: Dictionary = {}
	for p in slots:
		if not is_instance_valid(p) or p.is_queued_for_deletion():
			continue
		if not counts.has(p.product_id):
			counts[p.product_id] = []
		counts[p.product_id].append(p)

	var matched_id = ""
	for type_id in counts:
		if counts[type_id].size() >= 3:
			matched_id = type_id
			break

	if matched_id != "":
		_remove_match(matched_id)

func _remove_match(type_id: String) -> void:
	_prune_invalid_slots()
	var to_remove: Array[Product] = []
	var removed = 0
	for p in slots:
		if not is_instance_valid(p) or p.is_queued_for_deletion():
			continue
		if p.product_id == type_id and removed < 3:
			to_remove.append(p)
			removed += 1

	for p in to_remove:
		slots.erase(p)
		for i in range(history.size() - 1, -1, -1):
			if history[i] == type_id:
				history.remove_at(i)
				break
		if is_instance_valid(p):
			# Отцепляем от слота перед анимацией
			if p.get_parent():
				var global_pos := p.global_position
				p.get_parent().remove_child(p)
				add_child(p)
				p.global_position = global_pos
			p.play_match_animation()

	_rebuild_visuals()
	match_made.emit(type_id)
	AudioManager.play_match()

	if slots.size() >= MAX_SLOTS:
		tray_full.emit()

func _rebuild_visuals() -> void:
	_prune_invalid_slots()
	for i in range(slots_container.get_child_count()):
		var slot = slots_container.get_child(i)
		for c in slot.get_children():
			if not (c is Product and c in slots):
				c.queue_free()

	for i in range(slots.size()):
		var p = slots[i]
		if is_instance_valid(p) and not p.is_queued_for_deletion():
			var slot_node = slots_container.get_child(i)
			if p.get_parent() != slot_node:
				if p.get_parent():
					p.get_parent().remove_child(p)
				slot_node.add_child(p)
			p.position = Vector2(3, 3)

func undo_last() -> String:
	_prune_invalid_slots()
	if history.is_empty() or slots.is_empty():
		return ""
	var id = history.pop_back()
	var p = slots.pop_back()
	if is_instance_valid(p):
		p.queue_free()
	_rebuild_visuals()
	return id

func is_full() -> bool:
	_prune_invalid_slots()
	return slots.size() >= MAX_SLOTS

func is_empty() -> bool:
	_prune_invalid_slots()
	return slots.is_empty()

func get_occupied_count() -> int:
	_prune_invalid_slots()
	return slots.size()

func clear() -> void:
	for p in slots:
		if is_instance_valid(p):
			p.queue_free()
	slots.clear()
	history.clear()
	_rebuild_visuals()
