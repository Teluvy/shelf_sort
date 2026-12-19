class_name ProductData
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var color: Color = Color.WHITE
@export var emoji: String = "📦"

func _init(p_id: String = "", p_name: String = "", p_color: Color = Color.WHITE, p_emoji: String = "📦") -> void:
	id = p_id
	display_name = p_name
	color = p_color
	emoji = p_emoji
