extends Control

@onready var board: BoardManager = $VBox/BoardArea/Board
@onready var tray: TrayManager = $VBox/TrayArea/TrayMargin/Tray
@onready var level_label: Label = $VBox/Header/HeaderRow/LevelBadge/LevelLabel
@onready var coins_label: Label = $VBox/Header/HeaderRow/CoinsBadge/CoinsLabel
@onready var timer_label: Label = $VBox/Header/HeaderRow/TimerLabel
@onready var undo_btn: Button = $VBox/Controls/UndoButton
@onready var hint_btn: Button = $VBox/Controls/HintButton
@onready var pause_btn: Button = $VBox/Header/HeaderRow/PauseButton
@onready var win_panel: Panel = $WinPanel
@onready var lose_panel: Panel = $LosePanel
@onready var win_coins_label: Label = $WinPanel/VBox/CoinsReward
@onready var lose_reason_label: Label = $LosePanel/VBox/ReasonLabel
@onready var status_label: Label = $VBox/StatusLabel
@onready var tray_count_label: Label = $VBox/TrayArea/TrayMargin/Tray/TrayTitle

var free_undos: int = 1
var is_busy: bool = false
var time_left: float = 0.0
var has_timer: bool = false
var level_finished: bool = false

func _ready() -> void:
	_apply_visuals()
	win_panel.visible = false
	lose_panel.visible = false

	board.product_selected.connect(_on_product_selected)
	board.board_cleared.connect(_on_board_cleared)
	board.no_moves_left.connect(_on_no_moves)
	tray.match_made.connect(_on_match_made)
	tray.tray_full.connect(_on_tray_full)

	undo_btn.pressed.connect(_on_undo)
	hint_btn.pressed.connect(_on_hint)
	pause_btn.pressed.connect(_on_pause)

	$WinPanel/VBox/NextButton.pressed.connect(_on_next_level)
	$WinPanel/VBox/MenuButton.pressed.connect(_on_menu)
	$LosePanel/VBox/RetryButton.pressed.connect(_on_retry)
	$LosePanel/VBox/MenuButton.pressed.connect(_on_menu)

	GameManager.coins_changed.connect(func(_a): _update_ui())

	_load_level()


func _apply_visuals() -> void:
	$Background.color = Color("#f4e8d5")
	$VBox.add_theme_constant_override("separation", 12)
	var header: PanelContainer = $VBox/Header
	header.add_theme_stylebox_override("panel", VisualStyle.panel(Color("#6d4935"), Color("#593a2b"), 22))
	level_label.add_theme_color_override("font_color", Color("#fff4df"))
	coins_label.add_theme_color_override("font_color", Color("#ffdc86"))
	level_label.add_theme_font_size_override("font_size", 24)
	coins_label.add_theme_font_size_override("font_size", 22)
	pause_btn.custom_minimum_size = Vector2(58, 54)
	VisualStyle.style_button(pause_btn)
	pause_btn.text = "Ⅱ"
	status_label.add_theme_color_override("font_color", Color("#54835d"))
	status_label.add_theme_font_size_override("font_size", 20)
	var tray_panel: PanelContainer = $VBox/TrayArea
	tray_panel.add_theme_stylebox_override("panel", VisualStyle.panel(Color("#fff7e9"), Color("#e5c99f"), 24))
	tray_count_label.add_theme_color_override("font_color", Color("#76543b"))
	tray_count_label.add_theme_font_size_override("font_size", 18)
	VisualStyle.style_button(undo_btn)
	VisualStyle.style_button(hint_btn, true)
	undo_btn.custom_minimum_size = Vector2(170, 62)
	hint_btn.custom_minimum_size = Vector2(190, 62)
	_style_result_panel(win_panel, Color("#fff4dc"), Color("#e5bd70"))
	_style_result_panel(lose_panel, Color("#fff0e8"), Color("#e6b09c"))

func _style_result_panel(panel: Panel, fill: Color, border: Color) -> void:
	var shade: ColorRect = panel.get_child(0)
	shade.color = Color(0.20, 0.13, 0.09, 0.68)
	var card: Panel = Panel.new()
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.offset_left = -255
	card.offset_top = -210
	card.offset_right = 255
	card.offset_bottom = 210
	card.add_theme_stylebox_override("panel", VisualStyle.panel(fill, border, 30))
	panel.add_child(card)
	panel.move_child(card, 1) # карточка должна быть между затемнением и содержимым
	var content: VBoxContainer = panel.get_node("VBox")
	content.set_anchors_preset(Control.PRESET_CENTER)
	content.offset_left = -220
	content.offset_top = -145
	content.offset_right = 220
	content.offset_bottom = 145
	for child in content.get_children():
		if child is Label:
			child.add_theme_color_override("font_color", VisualStyle.INK)
			child.add_theme_font_size_override("font_size", 26 if child.name == "Title" else 21)
		elif child is Button:
			VisualStyle.style_button(child, child.name == "NextButton" or child.name == "RetryButton")
			child.custom_minimum_size.y = 58

func _process(delta: float) -> void:
	if not has_timer or level_finished:
		return
	if GameManager.state != GameManager.State.PLAYING:
		return
	time_left -= delta
	if time_left <= 0.0:
		time_left = 0.0
		_update_timer_ui()
		_lose("Время вышло!")
		return
	_update_timer_ui()

func _load_level() -> void:
	var level_num = GameManager.current_level_num
	var level_data = LevelManager.get_level(level_num)
	if level_data == null:
		push_error("Level data missing for %d" % level_num)
		return

	level_finished = false
	await board.setup(level_data)
	tray.clear()
	free_undos = 1
	is_busy = false
	status_label.text = ""
	win_panel.visible = false
	lose_panel.visible = false

	has_timer = level_data.time_limit > 0.0
	time_left = level_data.time_limit
	timer_label.visible = has_timer
	_update_timer_ui()
	_update_ui()
	_update_tray_title()

func _update_timer_ui() -> void:
	if not has_timer:
		timer_label.text = ""
		return
	var sec = int(ceil(time_left))
	var m = sec / 60
	var s = sec % 60
	timer_label.text = "⏱ %d:%02d" % [m, s]
	if time_left < 15.0:
		timer_label.modulate = Color(1.0, 0.3, 0.3)
	else:
		timer_label.modulate = Color.WHITE

func _update_ui() -> void:
	level_label.text = "Уровень %d" % GameManager.current_level_num
	coins_label.text = "⭐ %d" % SaveManager.coins
	if free_undos > 0:
		undo_btn.text = "↶ Отмена (%d)" % free_undos
	else:
		undo_btn.text = "↶ Отмена (30⭐)"
	hint_btn.text = "💡 Подсказка (50⭐)"

func _update_tray_title() -> void:
	var occupied = tray.get_occupied_count()
	tray_count_label.text = "Зона сортировки  %d / 7" % occupied

func _on_product_selected(product: Product) -> void:
	if is_busy or level_finished:
		return
	if GameManager.state != GameManager.State.PLAYING:
		return
	if product.is_locked or not product.is_available:
		return
	if not tray.can_add():
		status_label.text = "Зона сортировки заполнена!"
		return

	is_busy = true
	AudioManager.play_move()

	var prod_id = product.product_id
	board.remove_product(product)

	var tw = create_tween()
	tw.tween_property(product, "scale", Vector2(0.3, 0.3), 0.12)
	tw.parallel().tween_property(product, "modulate:a", 0.0, 0.12)
	tw.tween_callback(func():
		if is_instance_valid(product):
			product.queue_free()
		tray.add_by_id(prod_id)
		_update_tray_title()
		is_busy = false
		_check_end()
	)

func _on_match_made(_id: String) -> void:
	_update_tray_title()
	status_label.text = "Тройка! 🎉"
	get_tree().create_timer(0.7).timeout.connect(func():
		if is_instance_valid(status_label):
			status_label.text = ""
	)
	# После тройки могли открыться новые товары — проверить no moves не нужно сразу

func _on_tray_full() -> void:
	get_tree().create_timer(0.4).timeout.connect(func():
		if level_finished:
			return
		if tray.is_full():
			_lose("Зона сортировки заполнена!")
	)

func _on_board_cleared() -> void:
	get_tree().create_timer(0.3).timeout.connect(func():
		if not level_finished:
			_win()
	)

func _on_no_moves() -> void:
	# Нет доступных товаров, но поле не пустое
	get_tree().create_timer(0.35).timeout.connect(func():
		if level_finished:
			return
		if board.get_remaining_count() > 0 and board.get_available_products().is_empty():
			# Если в зоне есть потенциальные тройки — ещё не проигрыш
			# (матч обрабатывается асинхронно). Если зона не полная и нет доступных — проигрыш.
			if not tray.is_full():
				_lose("Нет доступных товаров!")
	)

func _check_end() -> void:
	if level_finished:
		return
	if board.get_remaining_count() == 0:
		_win()
	elif tray.is_full():
		get_tree().create_timer(0.45).timeout.connect(func():
			if level_finished:
				return
			if tray.is_full():
				_lose("Зона сортировки заполнена!")
		)

func _win() -> void:
	if level_finished:
		return
	level_finished = true
	GameManager.on_level_won()
	AudioManager.play_win()
	win_coins_label.text = "+%d монет" % EconomyManager.get_level_reward()
	win_panel.visible = true

func _lose(reason: String = "Поражение") -> void:
	if level_finished:
		return
	level_finished = true
	GameManager.on_level_lost()
	AudioManager.play_lose()
	lose_reason_label.text = reason
	lose_panel.visible = true

func _on_undo() -> void:
	if is_busy or level_finished:
		return
	if free_undos > 0:
		free_undos -= 1
		_perform_undo()
	elif EconomyManager.can_afford_undo():
		if EconomyManager.buy_undo():
			_perform_undo()
		else:
			status_label.text = "Недостаточно монет"
	else:
		status_label.text = "Недостаточно монет"
	_update_ui()

func _perform_undo() -> void:
	var id = tray.undo_last()
	if id != "":
		status_label.text = "Ход отменён"
		AudioManager.play_click()
		_update_tray_title()
	_update_ui()

func _on_hint() -> void:
	if level_finished:
		return
	if not EconomyManager.can_afford_hint():
		status_label.text = "Недостаточно монет"
		return
	if not EconomyManager.buy_hint():
		return

	var group = board.find_hint_group()
	if group.is_empty():
		status_label.text = "Нет доступных комбинаций"
	else:
		for p in group:
			var tw = create_tween()
			tw.tween_property(p, "modulate", Color(1.4, 1.4, 0.4), 0.25)
			tw.tween_property(p, "modulate", Color.WHITE, 0.35)
		status_label.text = "Подсказка: эти товары"
		AudioManager.play_hint()
	_update_ui()

func _on_pause() -> void:
	GameManager.go_to_menu()

func _on_next_level() -> void:
	win_panel.visible = false
	var next_level := GameManager.current_level_num
	if next_level > LevelManager.get_max_levels():
		GameManager.go_to_menu()
		return
	GameManager.start_level(next_level)

func _on_retry() -> void:
	lose_panel.visible = false
	GameManager.restart_level()

func _on_menu() -> void:
	GameManager.go_to_menu()
