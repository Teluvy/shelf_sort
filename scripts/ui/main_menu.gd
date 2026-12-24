extends Control

@onready var coins_label: Label = $VBox/CoinsPanel/CoinsLabel
@onready var play_btn: Button = $VBox/PlayButton
@onready var level_label: Label = $VBox/LevelInfo
@onready var settings_btn: Button = $VBox/SettingsButton

func _ready() -> void:
	play_btn.pressed.connect(_on_play)
	settings_btn.pressed.connect(_on_settings)
	if has_node("VBox/ResetButton"):
		$VBox/ResetButton.pressed.connect(_on_reset)
	_apply_visuals()
	_update_ui()
	GameManager.set_state(GameManager.State.MENU)

func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color("#f5e8d2"))
	draw_circle(Vector2(w * 0.12, h * 0.12), 145.0, Color(1.0, 0.97, 0.87, 0.62))
	draw_circle(Vector2(w * 0.91, h * 0.78), 190.0, Color(0.88, 0.77, 0.60, 0.22))
	draw_circle(Vector2(w * 0.88, h * 0.16), 34.0, Color(1.0, 1.0, 1.0, 0.24))
	for i in range(9):
		var x := fposmod(float(i) * 91.0 + 34.0, maxf(1.0, w))
		var y := fposmod(float(i) * 137.0 + 65.0, maxf(1.0, h))
		draw_circle(Vector2(x, y), 2.5 if i % 2 == 0 else 1.5, Color(0.72, 0.54, 0.34, 0.18))

func _apply_visuals() -> void:
	$Background.color = Color(0, 0, 0, 0)
	var vbox: VBoxContainer = $VBox
	vbox.add_theme_constant_override("separation", 16)
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.offset_left = -300
	vbox.offset_top = -400
	vbox.offset_right = 300
	vbox.offset_bottom = 400
	var title: Label = $VBox/Title
	title.text = "Shelf Sort"
	title.add_theme_color_override("font_color", Color("#5a3c2c"))
	title.add_theme_font_size_override("font_size", 68)
	var subtitle: Label = $VBox/Subtitle
	subtitle.add_theme_color_override("font_color", Color("#987b61"))
	subtitle.add_theme_font_size_override("font_size", 21)
	var coin_panel: PanelContainer = $VBox/CoinsPanel
	coin_panel.add_theme_stylebox_override("panel", VisualStyle.panel(Color("#fff7e8"), Color("#e8c98f"), 24))
	coins_label.add_theme_color_override("font_color", Color("#93601f"))
	coins_label.add_theme_font_size_override("font_size", 27)
	level_label.add_theme_color_override("font_color", VisualStyle.INK)
	level_label.add_theme_font_size_override("font_size", 23)
	VisualStyle.style_button(play_btn, true)
	play_btn.custom_minimum_size = Vector2(0, 82)
	play_btn.text = "▶   НАЧАТЬ ИГРУ"
	VisualStyle.style_button(settings_btn)
	settings_btn.custom_minimum_size = Vector2(0, 58)
	if has_node("VBox/ResetButton"):
		var reset: Button = $VBox/ResetButton
		VisualStyle.style_button(reset)
		reset.modulate = Color(0.8, 0.65, 0.55)
		reset.custom_minimum_size = Vector2(0, 48)

func _update_ui() -> void:
	coins_label.text = "✦  %d монет" % SaveManager.coins
	level_label.text = "ВАШ ПРОГРЕСС     •     УРОВЕНЬ %d / %d" % [SaveManager.current_level, LevelManager.get_max_levels()]
	settings_btn.text = "♫   Звук включён" if SaveManager.sound_enabled else "♫   Звук выключен"

func _on_play() -> void:
	GameManager.current_level_num = SaveManager.current_level
	GameManager.start_level(SaveManager.current_level)

func _on_settings() -> void:
	SaveManager.sound_enabled = not SaveManager.sound_enabled
	SaveManager.save_game()
	_update_ui()

func _on_reset() -> void:
	SaveManager.current_level = 1
	SaveManager.max_unlocked_level = 1
	SaveManager.coins = 100
	SaveManager.save_game()
	GameManager.current_level_num = 1
	_update_ui()
