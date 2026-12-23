class_name Products
extends RefCounted

static var catalog: Dictionary = {}

static func _static_init() -> void:
	_register_all()

static func _register_all() -> void:
	catalog.clear()
	_add("milk", "Молоко", Color("#E8F4FC"), "🥛")
	_add("apple", "Яблоко", Color("#FF6B6B"), "🍎")
	_add("bread", "Хлеб", Color("#E8C07A"), "🍞")
	_add("juice", "Сок", Color("#FFA500"), "🧃")
	_add("cookie", "Печенье", Color("#DEB887"), "🍪")
	_add("cheese", "Сыр", Color("#FFD700"), "🧀")
	_add("banana", "Банан", Color("#FFE135"), "🍌")
	_add("can", "Консервы", Color("#A9A9A9"), "🥫")
	_add("egg", "Яйца", Color("#FFFACD"), "🥚")
	_add("tomato", "Помидор", Color("#FF4500"), "🍅")
	_add("carrot", "Морковь", Color("#FF8C00"), "🥕")
	_add("grape", "Виноград", Color("#9370DB"), "🍇")
	_add("fish", "Рыба", Color("#87CEEB"), "🐟")
	_add("meat", "Мясо", Color("#CD5C5C"), "🥩")
	_add("pepper", "Перец", Color("#32CD32"), "🫑")
	_add("onion", "Лук", Color("#DDA0DD"), "🧅")

static func _add(id: String, name: String, color: Color, emoji: String) -> void:
	var tex := "res://assets/textures/products/%s.png" % id
	var data := ProductData.new(id, name, color, emoji, tex)
	catalog[id] = data

static func get_product(id: String) -> ProductData:
	if catalog.is_empty():
		_register_all()
	return catalog.get(id, ProductData.new(id, id, Color.WHITE, "❓"))

static func get_all_ids() -> Array[String]:
	if catalog.is_empty():
		_register_all()
	var ids: Array[String] = []
	for k in catalog.keys():
		ids.append(str(k))
	return ids
