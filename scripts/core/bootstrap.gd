extends Node

func _ready() -> void:
	# Ensure products catalog is ready
	var _p = preload("res://resources/products/products.gd")
	_p._register_all()
	# Go to main menu
	get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn")
