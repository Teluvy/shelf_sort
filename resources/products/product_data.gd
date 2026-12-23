class_name ProductData
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var color: Color = Color.WHITE
@export var emoji: String = "📦"
@export var texture_path: String = ""

func _init(p_id: String = "", p_name: String = "", p_color: Color = Color.WHITE, p_emoji: String = "📦", p_tex: String = "") -> void:
	id = p_id
	display_name = p_name
	color = p_color
	emoji = p_emoji
	texture_path = p_tex

func get_texture() -> Texture2D:
	if texture_path.is_empty():
		return null
	if ResourceLoader.exists(texture_path):
		return load(texture_path) as Texture2D
	return null
