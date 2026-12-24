class_name ShowcaseData
extends Resource

## square | wide | tall | large | narrow
@export var kind: String = "square"
## Позиция в сетке стеллажа (col, row) в условных единицах 1x1
@export var grid_pos: Vector2i = Vector2i.ZERO
## Размер в единицах сетки (w, h), например (2,1) = wide
@export var grid_span: Vector2i = Vector2i(1, 1)
@export var slots: Array = []
@export var accent: Color = Color(0.85, 0.70, 0.48)

func _init(
	p_kind: String = "square",
	p_pos: Vector2i = Vector2i.ZERO,
	p_slots: Array = [],
	p_accent: Color = Color(0.85, 0.70, 0.48),
	p_span: Vector2i = Vector2i(1, 1)
) -> void:
	kind = p_kind
	grid_pos = p_pos
	slots = p_slots
	accent = p_accent
	grid_span = p_span
	_auto_span()

func _auto_span() -> void:
	if grid_span != Vector2i(1, 1):
		return
	match kind:
		"wide":
			grid_span = Vector2i(2, 1)
		"tall":
			grid_span = Vector2i(1, 2)
		"large":
			grid_span = Vector2i(2, 2)
		"narrow":
			grid_span = Vector2i(1, 1)
		"deep":
			grid_span = Vector2i(2, 1)
		_:
			grid_span = Vector2i(1, 1)

func get_pixel_size(unit: float = 90.0, frame: float = 10.0) -> Vector2:
	return Vector2(
		grid_span.x * unit + frame * 2,
		grid_span.y * unit + frame * 2
	)
