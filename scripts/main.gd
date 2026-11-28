extends Control

var clock_label: Label
var status_label: Label
var message_label: Label
var world_panel: ColorRect
var action_panel: HBoxContainer
var elapsed := 0.0

func _ready() -> void:
	_build_interface()
	GameState.state_changed.connect(_refresh)
	GameState.notification_requested.connect(_show_message)
	GameState.jail_sequence_started.connect(_show_jail_scene)
	_refresh()

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= 8.0 and not GameState.is_in_jail:
		elapsed = 0.0
		GameState.advance_hour()

func _build_interface() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("#293b2b")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	world_panel = ColorRect.new()
	world_panel.color = Color("#58734a")
	world_panel.anchor_left = 0.04
	world_panel.anchor_top = 0.08
	world_panel.anchor_right = 0.96
	world_panel.anchor_bottom = 0.78
	add_child(world_panel)

	var title := Label.new()
	title.text = "MEDIEVAL SURVIVAL"
	title.add_theme_font_size_override("font_size", 30)
	title.position = Vector2(30, 18)
	world_panel.add_child(title)

	clock_label = Label.new()
	clock_label.position = Vector2(30, 70)
	clock_label.add_theme_font_size_override("font_size", 22)
	world_panel.add_child(clock_label)

	status_label = Label.new()
	status_label.position = Vector2(30, 115)
	status_label.add_theme_font_size_override("font_size", 20)
	world_panel.add_child(status_label)

	message_label = Label.new()
	message_label.anchor_left = 0.12
	message_label.anchor_right = 0.88
	message_label.anchor_top = 0.80
	message_label.anchor_bottom = 0.90
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 18)
	add_child(message_label)

	action_panel = HBoxContainer.new()
	action_panel.anchor_left = 0.04
	action_panel.anchor_right = 0.96
	action_panel.anchor_top = 0.91
	action_panel.anchor_bottom = 0.99
	action_panel.add_theme_constant_override("separation", 12)
	add_child(action_panel)

	_add_button("Comprar maçã (5)", GameState.buy_apple)
	_add_button("Dormir", GameState.sleep_until_morning)
	_add_button("Status", _show_status)
	_add_button("Salvar", _save)
	_add_button("Sair", _exit_game)

func _add_button(label_text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = label_text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 48
	button.pressed.connect(callback)
	action_panel.add_child(button)

func _refresh() -> void:
	if not is_instance_valid(clock_label):
		return
	var period := "manhã" if GameState.hour < 12 else ("tarde" if GameState.hour < 20 else "noite")
	clock_label.text = "Dia %d  |  %02d:00  |  %s" % [GameState.day, GameState.hour, period]
	status_label.text = "Hyato Corvü, 18 anos  |  Vida: %d/100  |  Moedas: %d  |  Maçãs: %d  |  %s" % [GameState.health, GameState.coins, GameState.apples, GameState.civil_status]

func _show_message(message: String) -> void:
	message_label.text = message
	_refresh()

func _show_status() -> void:
	var relationship := GameState.girlfriend_name if GameState.girlfriend_id != "" else "Nenhuma"
	_show_message("Nome: Hyato Corvü | Idade: 18 | Estado civil: %s | Namorada: %s" % [GameState.civil_status, relationship])

func _save() -> void:
	GameState.save_game()
	_show_message("Jogo salvo!")

func _exit_game() -> void:
	GameState.save_game()
	get_tree().quit()

func _show_jail_scene() -> void:
	world_panel.color = Color("#24242a")
	_show_message("ATRÁS DAS GRADES — 7 meses depois...")
