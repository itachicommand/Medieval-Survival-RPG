extends Control

const GAME_SCENE := "res://scenes/Main.tscn"
const SAVE_PATH := "user://medieval_survival_save.json"
const SETTINGS_PATH := "user://settings.cfg"
var settings_panel: PanelContainer
var menu_buttons: VBoxContainer

func _ready() -> void:
	_load_settings()
	_build_menu()

func _build_menu() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.texture = load("res://assets/menu/medieval_title_background.svg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.035, 0.045, 0.055, 0.48)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var content := VBoxContainer.new()
	content.set_anchors_preset(Control.PRESET_CENTER)
	content.position = Vector2(-230, -245)
	content.size = Vector2(460, 490)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 13)
	add_child(content)

	var eyebrow := Label.new()
	eyebrow.text = "✦  UMA JORNADA EM UM MUNDO VIVO  ✦"
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_font_size_override("font_size", 15)
	eyebrow.add_theme_color_override("font_color", Color("#f5d99c"))
	content.add_child(eyebrow)

	var title := Label.new()
	title.text = "MEDIEVAL\nSURVIVAL RPG"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color("#fff0c9"))
	title.add_theme_color_override("font_shadow_color", Color("#201713"))
	title.add_theme_constant_override("shadow_offset_x", 4)
	title.add_theme_constant_override("shadow_offset_y", 5)
	content.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Explore. Sobreviva. Construa sua própria história."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", Color("#f8dfb4"))
	content.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 12
	content.add_child(spacer)
	menu_buttons = VBoxContainer.new()
	menu_buttons.add_theme_constant_override("separation", 10)
	content.add_child(menu_buttons)
	_add_menu_button("▶   NOVO JOGO", _new_game, true)
	if FileAccess.file_exists(SAVE_PATH):
		_add_menu_button("CONTINUAR", _continue_game)
	_add_menu_button("CONFIGURAÇÕES", _open_settings)
	_add_menu_button("CRÉDITOS", _show_credits)
	_add_menu_button("SAIR", _quit_game)
	var footer := Label.new()
	footer.text = "HYATO CORVÜ  •  18 ANOS  •  50 MOEDAS"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 12)
	footer.add_theme_color_override("font_color", Color("#e8d3ad"))
	content.add_child(footer)

func _add_menu_button(caption: String, action: Callable, primary := false) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(300, 48)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 18 if primary else 16)
	button.add_theme_color_override("font_color", Color("#fff1d4"))
	button.add_theme_stylebox_override("normal", _button_style(Color("#76502f") if primary else Color("#293d35"), Color("#f0c878")))
	button.add_theme_stylebox_override("hover", _button_style(Color("#9b6c3b"), Color("#ffe4a3")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#1d2b26"), Color("#fff0c4")))
	button.pressed.connect(action)
	menu_buttons.add_child(button)

func _button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(5)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	return style

func _new_game() -> void:
	GameState.reset_new_game()
	get_tree().change_scene_to_file(GAME_SCENE)

func _continue_game() -> void:
	GameState.load_game()
	get_tree().change_scene_to_file(GAME_SCENE)

func _open_settings() -> void:
	if is_instance_valid(settings_panel):
		settings_panel.queue_free()
	settings_panel = PanelContainer.new()
	settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	settings_panel.position = Vector2(-220, -180)
	settings_panel.custom_minimum_size = Vector2(440, 360)
	settings_panel.add_theme_stylebox_override("panel", _button_style(Color("#182720"), Color("#e0b76c")))
	settings_panel.z_index = 5
	add_child(settings_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	settings_panel.add_child(layout)
	var heading := Label.new()
	heading.text = "CONFIGURAÇÕES"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 24)
	layout.add_child(heading)
	_add_volume_control(layout, "Volume geral", "Master")
	_add_volume_control(layout, "Música", "Music")
	_add_volume_control(layout, "Efeitos sonoros", "SFX")
	var fullscreen := CheckButton.new()
	fullscreen.text = "Tela cheia"
	fullscreen.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	fullscreen.toggled.connect(func(enabled: bool):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED)
		_save_settings()
	)
	layout.add_child(fullscreen)
	var pixel_note := Label.new()
	pixel_note.text = "Arte pixelada: filtro nearest (sem suavização)."
	pixel_note.add_theme_font_size_override("font_size", 12)
	layout.add_child(pixel_note)
	var close := Button.new()
	close.text = "VOLTAR"
	close.custom_minimum_size.y = 42
	close.pressed.connect(func(): settings_panel.queue_free())
	layout.add_child(close)

func _add_volume_control(parent: VBoxContainer, caption: String, bus_name: String) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	var row := VBoxContainer.new()
	var label := Label.new()
	label.text = caption
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.value = db_to_linear(AudioServer.get_bus_volume_db(index)) * 100.0
	slider.value_changed.connect(func(value: float):
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value / 100.0, 0.001)))
		_save_settings()
	)
	row.add_child(slider)
	parent.add_child(row)

func _show_credits() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "CRÉDITOS"
	dialog.dialog_text = "Medieval Survival RPG\nCriado por ItachiDEV cmd\nDesenvolvido em Godot 4.\n\nUm mundo. Milhares de histórias."
	add_child(dialog)
	dialog.popup_centered()

func _quit_game() -> void:
	get_tree().quit()

func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	var mode := int(config.get_value("display", "window_mode", DisplayServer.WINDOW_MODE_WINDOWED))
	DisplayServer.window_set_mode(mode)
	for bus_name in ["Master", "Music", "SFX"]:
		var index := AudioServer.get_bus_index(bus_name)
		if index >= 0:
			var volume := float(config.get_value("audio", bus_name, 1.0))
			AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.001)))

func _save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("display", "window_mode", DisplayServer.window_get_mode())
	for bus_name in ["Master", "Music", "SFX"]:
		var index := AudioServer.get_bus_index(bus_name)
		if index >= 0:
			config.set_value("audio", bus_name, db_to_linear(AudioServer.get_bus_volume_db(index)))
	config.save(SETTINGS_PATH)
