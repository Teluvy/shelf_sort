extends Control

@onready var board: BoardManager = $VBox/BoardArea/Board
@onready var tray: TrayManager = $VBox/TrayArea/Tray
@onready var level_label: Label = $VBox/Header/LevelLabel
@onready var coins_label: Label = $VBox/Header/CoinsLabel
@onready var undo_btn: Button = $VBox/Controls/UndoButton
@onready var hint_btn: Button = $VBox/Controls/HintButton
@onready var pause_btn: Button = $VBox/Header/PauseButton
@onready var win_panel: Panel = $WinPanel
@onready var lose_panel: Panel = $LosePanel
@onready var win_coins_label: Label = $WinPanel/VBox/CoinsReward
@onready var status_label: Label = $VBox/StatusLabel

var free_undos: int = 1
var is_busy: bool = false

func _ready() -> void:
	win_panel.visible = false
	lose_panel.visible = false
	
	board.product_selected.connect(_on_product_selected)
	board.board_cleared.connect(_on_board_cleared)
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

func _load_level() -> void:
	var level_num = GameManager.current_level_num
	var level_data = LevelManager.get_level(level_num)
	if level_data == null:
		push_error("Level data missing for %d" % level_num)
		return
	board.setup(level_data)
	tray.clear()
	free_undos = 1
	is_busy = false
	status_label.text = ""
	win_panel.visible = false
	lose_panel.visible = false
	_update_ui()

func _update_ui() -> void:
	level_label.text = "Уровень %d" % GameManager.current_level_num
	coins_label.text = "⭐ %d" % SaveManager.coins
	if free_undos > 0:
		undo_btn.text = "↶ Отмена (%d)" % free_undos
	else:
		undo_btn.text = "↶ Отмена (30⭐)"
	hint_btn.text = "💡 Подсказка (50⭐)"

func _on_product_selected(product: Product) -> void:
	if is_busy or GameManager.state != GameManager.State.PLAYING:
		return
	if product.is_locked:
		return
	if not tray.can_add():
		status_label.text = "Зона сортировки заполнена!"
		return
	
	is_busy = true
	AudioManager.play_move()
	
	var prod_id = product.product_id
	board.remove_product(product)
	
	# Quick fade out
	var tw = create_tween()
	tw.tween_property(product, "scale", Vector2(0.3, 0.3), 0.12)
	tw.parallel().tween_property(product, "modulate:a", 0.0, 0.12)
	tw.tween_callback(func():
		if is_instance_valid(product):
			product.queue_free()
		tray.add_by_id(prod_id)
		is_busy = false
		_check_end()
	)

func _on_match_made(_id: String) -> void:
	status_label.text = "Тройка! 🎉"
	get_tree().create_timer(0.7).timeout.connect(func():
		if is_instance_valid(status_label):
			status_label.text = ""
	)

func _on_tray_full() -> void:
	get_tree().create_timer(0.35).timeout.connect(func():
		if tray.is_full():
			_lose()
	)

func _on_board_cleared() -> void:
	get_tree().create_timer(0.3).timeout.connect(_win)

func _check_end() -> void:
	if board.products.is_empty():
		_win()
	elif tray.is_full():
		get_tree().create_timer(0.4).timeout.connect(func():
			if tray.is_full():
				_lose()
		)

func _win() -> void:
	if GameManager.state == GameManager.State.WIN:
		return
	GameManager.on_level_won()
	AudioManager.play_win()
	win_coins_label.text = "+%d монет" % EconomyManager.get_level_reward()
	win_panel.visible = true

func _lose() -> void:
	if GameManager.state == GameManager.State.LOSE:
		return
	GameManager.on_level_lost()
	AudioManager.play_lose()
	lose_panel.visible = true

func _on_undo() -> void:
	if is_busy:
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
		# For MVP we don't restore exact position on board, just note it
		status_label.text = "Ход отменён (товар потерян с поля — упрощённо)"
		# In a fuller version we would keep a reference and re-add to board
		AudioManager.play_click()
	_update_ui()

func _on_hint() -> void:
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
	GameManager.start_level(GameManager.current_level_num)

func _on_retry() -> void:
	lose_panel.visible = false
	GameManager.restart_level()

func _on_menu() -> void:
	GameManager.go_to_menu()
