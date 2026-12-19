extends Control

@onready var coins_label: Label = $VBox/CoinsLabel
@onready var play_btn: Button = $VBox/PlayButton
@onready var level_label: Label = $VBox/LevelInfo
@onready var settings_btn: Button = $VBox/SettingsButton

func _ready() -> void:
	play_btn.pressed.connect(_on_play)
	settings_btn.pressed.connect(_on_settings)
	_update_ui()
	GameManager.set_state(GameManager.State.MENU)

func _update_ui() -> void:
	coins_label.text = "⭐ %d монет" % SaveManager.coins
	level_label.text = "Уровень %d / %d" % [SaveManager.current_level, LevelManager.get_max_levels()]
	settings_btn.text = "🔊 Звук: Вкл" if SaveManager.sound_enabled else "🔇 Звук: Выкл"

func _on_play() -> void:
	GameManager.start_level()

func _on_settings() -> void:
	SaveManager.sound_enabled = not SaveManager.sound_enabled
	SaveManager.save_game()
	_update_ui()
