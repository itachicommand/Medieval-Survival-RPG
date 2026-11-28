extends Control
const WORLD_SCRIPT=preload("res://scripts/world_controller.gd")
const TRADE_SCRIPT=preload("res://scripts/apple_trade.gd")
const WITCH_SCRIPT=preload("res://scripts/witch_rumor_system.gd")
const SOCIAL_SCRIPT=preload("res://scripts/social_events.gd")
const DIALOGUE_SCRIPT=preload("res://scripts/npc_dialogue_system.gd")
const JOYSTICK_SCRIPT=preload("res://scripts/virtual_joystick.gd")
var world_view
var clock_label:Label
var status_label:Label
var message_label:Label
var trade_system
var nearby_npc:Node
var elapsed:=0.0
var jail_overlay:ColorRect
var social_system
var girlfriend_icon:Label
var duplicate_elapsed := 0.0
var health_warning: Control
var witch_system
var newspaper_panel: PanelContainer
var menu_panel: PanelContainer
var menu_content: VBoxContainer
var menu_tab := "Status"
var history_entries: Array[String] = []
var interaction_bar: HBoxContainer
var conversation_panel: PanelContainer
var conversation_system
var conversation_text: Label
var conversation_choices: VBoxContainer
var active_conversation := false
var night_overlay: CanvasModulate
var sleep_overlay: ColorRect
var sleep_button: Button
var near_home := false
var shop_button: Button
var assassinate_button: Button
var donate_button: Button
var house_button: Button
var near_house_id := ""
var outside_house_position := Vector2.ZERO
var interior_overlay: Control
func _ready()->void:
	history_entries = GameState.history_entries.duplicate()
	_setup_input()
	_build_ui()
	world_view=Node2D.new()
	world_view.set_script(WORLD_SCRIPT)
	add_child(world_view)
	move_child(world_view, 1)
	night_overlay = CanvasModulate.new()
	night_overlay.color = Color.WHITE
	world_view.add_child(night_overlay)
	world_view.move_child(night_overlay, 0)
	trade_system=TRADE_SCRIPT.new()
	add_child(trade_system)
	trade_system.trade_message.connect(_show_message)
	social_system=SOCIAL_SCRIPT.new()
	add_child(social_system)
	conversation_system=DIALOGUE_SCRIPT.new()
	add_child(conversation_system)
	add_to_group("game_ui")
	social_system.girlfriend_icon_changed.connect(_set_girlfriend_icon)
	witch_system=WITCH_SCRIPT.new()
	add_child(witch_system)
	witch_system.newspaper_ready.connect(_show_newspaper)
	GameState.state_changed.connect(_refresh)
	GameState.notification_requested.connect(_on_notification)
	GameState.jail_sequence_started.connect(_show_jail_scene)
	GameState.betrayal_started.connect(_spawn_ex_girlfriend)
	_refresh()
	if GameState.is_in_jail:_show_jail_scene()
func _setup_input()->void:
	var keys={"move_left":[KEY_A,KEY_LEFT],"move_right":[KEY_D,KEY_RIGHT],"move_up":[KEY_W,KEY_UP],"move_down":[KEY_S,KEY_DOWN]}
	for action in keys:
		if not InputMap.has_action(action):InputMap.add_action(action)
		for code in keys[action]:
			var event:=InputEventKey.new()
			event.physical_keycode=code
			InputMap.action_add_event(action,event)
func _process(delta:float)->void:
	if GameState.is_in_jail:return
	elapsed+=delta
	_update_daylight(delta)
	if GameState.is_petrified:
		GameState.petrification_seconds_left = maxf(0.0, GameState.petrification_seconds_left - delta)
		if GameState.petrification_seconds_left <= 0.0:
			GameState.is_petrified = false
			GameState.notification_requested.emit("A maldição terminou. Hyato voltou ao normal.")
			GameState.save_game()
		return
	if GameState.is_sleeping:
		return
	if elapsed>=8.0:
		elapsed=0.0
		GameState.advance_hour()
	_update_nearby()
func _build_ui()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background:=ColorRect.new()
	background.color=Color("#202b25")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var hud:=PanelContainer.new()
	hud.position=Vector2(10,10)
	hud.custom_minimum_size=Vector2(390,66)
	hud.add_theme_stylebox_override("panel",_panel_style(Color("#17251f"),Color("#c49a55"),2,12))
	add_child(hud)
	var column:=VBoxContainer.new()
	column.add_theme_constant_override("separation",3)
	hud.add_child(column)
	clock_label=Label.new()
	column.add_child(clock_label)
	status_label=Label.new()
	column.add_child(status_label)
	girlfriend_icon=Label.new()
	girlfriend_icon.text="♥  Ela está de olho!"
	girlfriend_icon.position=Vector2(440,16)
	girlfriend_icon.add_theme_color_override("font_color",Color("#ff9bb5"))
	girlfriend_icon.visible=false
	add_child(girlfriend_icon)
	var menu_button:=Button.new()
	menu_button.text="⋯"
	menu_button.tooltip_text="Abrir menu"
	menu_button.anchor_left=1.0
	menu_button.anchor_right=1.0
	menu_button.position=Vector2(-72,10)
	menu_button.size=Vector2(60,54)
	menu_button.add_theme_font_size_override("font_size",32)
	_style_button(menu_button)
	menu_button.pressed.connect(_toggle_menu)
	add_child(menu_button)
	health_warning=Control.new()
	health_warning.mouse_filter=Control.MOUSE_FILTER_IGNORE
	health_warning.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(health_warning)
	for edge in range(4):
		var strip := ColorRect.new()
		strip.color = Color("#ed3030")
		if edge == 0: strip.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); strip.custom_minimum_size.y = 8
		elif edge == 1: strip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); strip.custom_minimum_size.y = 8
		elif edge == 2: strip.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE); strip.custom_minimum_size.x = 8
		else: strip.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE); strip.custom_minimum_size.x = 8
		strip.visible = false
		health_warning.add_child(strip)
	message_label=Label.new()
	message_label.anchor_left=0.18
	message_label.anchor_right=0.82
	message_label.anchor_top=0.79
	message_label.anchor_bottom=0.89
	message_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	message_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	message_label.add_theme_color_override("font_color",Color("#fff0cf"))
	add_child(message_label)
	var joystick=JOYSTICK_SCRIPT.new()
	joystick.position=Vector2(28,-150)
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.size=Vector2(120,120)
	joystick.direction_changed.connect(_on_joystick_direction)
	add_child(joystick)
	interaction_bar=HBoxContainer.new()
	interaction_bar.anchor_left=0.5
	interaction_bar.anchor_right=0.5
	interaction_bar.anchor_top=1.0
	interaction_bar.anchor_bottom=1.0
	interaction_bar.offset_left=-350
	interaction_bar.offset_right=350
	interaction_bar.offset_top=-62
	interaction_bar.offset_bottom=-8
	interaction_bar.add_theme_constant_override("separation",10)
	add_child(interaction_bar)
	_button(interaction_bar,"Conversar",func():_interact("talk"))
	_button(interaction_bar,"Beijar",func():_interact("kiss"))
	shop_button = _button(interaction_bar,"Comprar",func():_interact("shop"))
	assassinate_button = _button(interaction_bar,"Assassinar",func():_interact("assassinate"))
	donate_button = _button(interaction_bar,"Doar 5",func():_interact("donate"))
	house_button = _button(interaction_bar,"Entrar",func():_interact("enter_house"))
	shop_button.visible = false
	assassinate_button.visible = false
	donate_button.visible = false
	house_button.visible = false
	interaction_bar.visible=false
	sleep_button = Button.new()
	sleep_button.text = "Entrar e dormir"
	sleep_button.anchor_left = 0.5
	sleep_button.anchor_right = 0.5
	sleep_button.anchor_top = 1.0
	sleep_button.anchor_bottom = 1.0
	sleep_button.offset_left = -105
	sleep_button.offset_right = 105
	sleep_button.offset_top = -125
	sleep_button.offset_bottom = -72
	_style_button(sleep_button)
	sleep_button.pressed.connect(_start_sleep)
	sleep_button.visible = false
	add_child(sleep_button)

func _panel_style(fill:Color,border:Color,border_width:int=2,radius:int=12)->StyleBoxFlat:
	var style:=StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left=12
	style.content_margin_right=12
	style.content_margin_top=10
	style.content_margin_bottom=10
	return style

func _style_button(button:Button)->void:
	button.custom_minimum_size=Vector2(96,46)
	button.add_theme_font_size_override("font_size",16)
	button.add_theme_color_override("font_color",Color("#fff1d4"))
	button.add_theme_color_override("font_hover_color",Color("#ffffff"))
	button.add_theme_color_override("font_pressed_color",Color("#ffe0a0"))
	button.add_theme_stylebox_override("normal",_panel_style(Color("#344b3d"),Color("#c49a55"),2,10))
	button.add_theme_stylebox_override("hover",_panel_style(Color("#496b51"),Color("#f0c978"),2,10))
	button.add_theme_stylebox_override("pressed",_panel_style(Color("#202f29"),Color("#f5d28b"),3,10))
	button.add_theme_stylebox_override("focus",_panel_style(Color("#344b3d"),Color("#f0c978"),2,10))
	button.pressed.connect(func():
		var tween:=create_tween()
		tween.tween_property(button,"scale",Vector2(0.93,0.93),0.06)
		tween.tween_property(button,"scale",Vector2.ONE,0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)

func _button(parent:Node,text:String,callback:Callable)->Button:
	var button:=Button.new()
	button.text=text
	button.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	_style_button(button)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _toggle_menu()->void:
	if is_instance_valid(menu_panel):
		menu_panel.queue_free()
		menu_panel=null
		return
	menu_panel=PanelContainer.new()
	menu_panel.anchor_left=0.5
	menu_panel.anchor_right=0.5
	menu_panel.anchor_top=0.5
	menu_panel.anchor_bottom=0.5
	menu_panel.offset_left=-270
	menu_panel.offset_right=270
	menu_panel.offset_top=-255
	menu_panel.offset_bottom=255
	menu_panel.z_index=25
	menu_panel.add_theme_stylebox_override("panel",_panel_style(Color("#18231f"),Color("#d0a85e"),3,18))
	add_child(menu_panel)
	var outer:=VBoxContainer.new()
	outer.add_theme_constant_override("separation",10)
	menu_panel.add_child(outer)
	var header:=HBoxContainer.new()
	outer.add_child(header)
	var heading:=Label.new()
	heading.text="✦  MENU DO REINO"
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading.add_theme_font_size_override("font_size",22)
	heading.add_theme_color_override("font_color",Color("#f2d49b"))
	header.add_child(heading)
	var close:=Button.new()
	close.text="✕"
	close.custom_minimum_size=Vector2(48,42)
	_style_button(close)
	close.pressed.connect(func():
		menu_panel.queue_free()
		menu_panel=null
	)
	header.add_child(close)
	var tabs:=HBoxContainer.new()
	tabs.add_theme_constant_override("separation",5)
	outer.add_child(tabs)
	for tab in ["Status","Mapa","Histórico","Inventário","Ações"]:
		_button(tabs,tab,func():_show_menu_tab(tab))
	var menu_scroll:=ScrollContainer.new()
	menu_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	menu_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(menu_scroll)
	menu_content=VBoxContainer.new()
	menu_content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	menu_content.add_theme_constant_override("separation",8)
	menu_scroll.add_child(menu_content)
	_show_menu_tab(menu_tab)

func _show_menu_tab(tab:String)->void:
	menu_tab=tab
	if not is_instance_valid(menu_content):return
	for child in menu_content.get_children():
		child.queue_free()
	match tab:
		"Mapa":
			_build_map(menu_content)
		"Status":
			_add_menu_line("HYATO CORVÜ  •  18 anos")
			_add_menu_line("Vida: %d / 100" % GameState.health)
			_add_menu_line("Fome: %d / 100" % GameState.hunger)
			_add_menu_line("Sede: %d / 100" % GameState.thirst)
			_add_menu_line("Moedas: %d" % GameState.coins)
			_add_menu_line("Estado civil: %s" % GameState.civil_status)
			_add_menu_line("Namorada: %s" % (GameState.girlfriend_name if GameState.girlfriend_id!="" else "Nenhuma"))
			_add_menu_line("Dia %d  •  %02d:00" % [GameState.day,GameState.hour])
			_add_menu_line("Casas no mundo: %d" % GameState.total_houses)
		"Histórico":
			_add_menu_line("ÚLTIMOS ACONTECIMENTOS")
			if history_entries.is_empty():
				_add_menu_line("Sua história ainda está começando...")
			else:
				for entry in history_entries:
					_add_menu_line("• "+entry)
		"Inventário":
			_add_menu_line("MOCHILA DE HYATO")
			_add_menu_line("🍎 Maçãs: %d" % GameState.apples)
			_add_menu_line("Fome: %d / 100" % GameState.hunger)
			_add_menu_line("Sede: %d / 100" % GameState.thirst)
			_button(menu_content,"Comer uma maçã",func(): GameState.eat_apple(); _show_menu_tab("Inventário"))
			_button(menu_content,"Beber água",func(): GameState.drink_water(); _show_menu_tab("Inventário"))
			_add_menu_line("🔪 Facas: %d" % int(GameState.inventory.get("knife", 0)))
			_add_menu_line("🎁 Doações feitas a Marta: %d" % GameState.marta_generosity)
			_add_menu_line("👁 Suspeita do guarda: %d%%" % GameState.guard_suspicion)
			_add_menu_line("💰 Moedas: %d" % GameState.coins)
			_add_menu_line("💍 Aliança: %s" % ("Sim" if GameState.ring_owned else "Não"))
		"Ações":
			_add_menu_line("AÇÕES DO JOGO")
			_button(menu_content,"Comprar maçã • 5 moedas",GameState.buy_apple)
			_button(menu_content,"Comer uma maçã",GameState.eat_apple)
			_button(menu_content,"Beber água",GameState.drink_water)
			_button(menu_content,"Vender maçã • 5 moedas",func():trade_system.offer_apple(5))
			_button(menu_content,"Vender maçã • 10 moedas",func():trade_system.offer_apple(10))
			_button(menu_content,"Vender maçã • 40 moedas",func():trade_system.offer_apple(40))
			_button(menu_content,"Vender maçã • 99 moedas",func():trade_system.offer_apple(99))
			_button(menu_content,"Pedir empréstimo • 10",func():social_system.request_loan("loan_shark_01",10))
			_button(menu_content,"Pedir empréstimo • 20",func():social_system.request_loan("loan_shark_01",20))
			_button(menu_content,"Cobrar empréstimo",social_system.collect_loan)
			_button(menu_content,"Comprar aliança",social_system.wear_ring)
			_button(menu_content,"Salvar jogo",_save)
			_button(menu_content,"Sair do jogo",_exit_game)

func _add_menu_line(value:String)->void:
	var label:=Label.new()
	label.text=value
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color",Color("#f4e7cb"))
	menu_content.add_child(label)

func _on_notification(message:String)->void:
	history_entries.push_front(message)
	if history_entries.size()>100:
		history_entries.resize(100)
	GameState.record_history(message)
	_show_message(message)
	if is_instance_valid(menu_panel) and menu_tab=="Histórico":
		_show_menu_tab("Histórico")

func _on_joystick_direction(direction:Vector2)->void:
	for action in ["move_left","move_right","move_up","move_down"]:
		Input.action_release(action)
	if direction.x < -0.2: Input.action_press("move_left",abs(direction.x))
	elif direction.x > 0.2: Input.action_press("move_right",direction.x)
	if direction.y < -0.2: Input.action_press("move_up",abs(direction.y))
	elif direction.y > 0.2: Input.action_press("move_down",direction.y)

func _update_nearby()->void:
	nearby_npc=null
	near_house_id = ""
	near_home = false
	if GameState.is_inside_house:
		interaction_bar.visible = false
		return
	if not is_instance_valid(world_view) or not is_instance_valid(world_view.get("player")):
		interaction_bar.visible=false
		return
	var best:=115.0
	var nearest_door := 65.0
	for door in get_tree().get_nodes_in_group("house_door"):
		if not is_instance_valid(door):
			continue
		var door_distance: float = world_view.player.global_position.distance_to(door.global_position)
		if door_distance < nearest_door:
			nearest_door = door_distance
			near_house_id = str(door.get_meta("house_id", ""))
	near_home = world_view.player.global_position.distance_to(Vector2(1440,1160)) < 105.0
	if is_instance_valid(sleep_button):
		sleep_button.visible = near_home and GameState.hour >= 20 and not GameState.is_sleeping
	var near_woman := false
	for actor in world_view.get("npc_nodes"):
		if not is_instance_valid(actor) or not actor.visible:continue
		if actor.get("is_female") and actor.get("npc_id") != GameState.girlfriend_id and world_view.player.global_position.distance_to(actor.global_position) < 115.0:
			near_woman = true
		var d:float=world_view.player.global_position.distance_to(actor.global_position)
		if d<best:
			best=d
			nearby_npc=actor
	interaction_bar.visible=(is_instance_valid(nearby_npc) or near_house_id != "") and not active_conversation
	if is_instance_valid(house_button):
		house_button.visible = near_house_id != ""
	if is_instance_valid(shop_button):
		var nearby_role := str(nearby_npc.get_meta("special_role", "")) if is_instance_valid(nearby_npc) else ""
		shop_button.visible = nearby_role == "blacksmith" or nearby_role == "farmer"
	if is_instance_valid(donate_button):
		donate_button.visible = is_instance_valid(nearby_npc) and str(nearby_npc.get_meta("special_role", "")) == "beggar"
	if is_instance_valid(assassinate_button):
		var target_is_unique := is_instance_valid(nearby_npc) and bool(nearby_npc.get_meta("unique_character", false))
		var is_night := GameState.hour >= 20 or GameState.hour <= 4
		assassinate_button.visible = is_instance_valid(nearby_npc) and is_night and int(GameState.inventory.get("knife", 0)) > 0 and not target_is_unique and not GameState.dead_npc_ids.has(str(nearby_npc.get("npc_id")))
	social_system.check_jealousy(near_woman)
	duplicate_elapsed += get_process_delta_time()
	if duplicate_elapsed >= 3.0:
		duplicate_elapsed = 0.0
		social_system.check_duplicate_skins(world_view.get("npc_nodes"))
func _set_girlfriend_icon(show:bool)->void:
	if is_instance_valid(girlfriend_icon):girlfriend_icon.visible=show
func _interact(action:String)->void:
	if action == "enter_house":
		if near_house_id != "":
			_enter_house(near_house_id)
		return
	if not is_instance_valid(nearby_npc):
		return
	if action == "shop":
		var role := str(nearby_npc.get_meta("special_role", ""))
		if role == "blacksmith":
			GameState.buy_knife()
		elif role == "farmer":
			GameState.buy_harvest()
		return
	if action == "donate":
		GameState.donate_to_marta()
		return
	if action == "assassinate":
		if GameState.assassinate_npc(str(nearby_npc.get("npc_id")), str(nearby_npc.get("npc_name"))):
			if is_instance_valid(world_view):
				world_view.replace_npc_after_death(nearby_npc)
			else:
				nearby_npc.queue_free()
			nearby_npc = null
			_update_nearby()
		return
	nearby_npc.call("interact",action)

func start_conversation(npc_name:String)->void:
	if is_instance_valid(conversation_panel):conversation_panel.queue_free()
	active_conversation=true
	interaction_bar.visible=false
	conversation_panel=PanelContainer.new()
	conversation_panel.anchor_left=0.5
	conversation_panel.anchor_right=0.5
	conversation_panel.anchor_top=0.5
	conversation_panel.anchor_bottom=0.5
	conversation_panel.offset_left=-280
	conversation_panel.offset_right=280
	conversation_panel.offset_top=-245
	conversation_panel.offset_bottom=245
	conversation_panel.z_index=35
	conversation_panel.add_theme_stylebox_override("panel",_panel_style(Color("#18231f"),Color("#d0a85e"),3,18))
	add_child(conversation_panel)
	var layout:=VBoxContainer.new()
	layout.add_theme_constant_override("separation",9)
	conversation_panel.add_child(layout)
	var header:=HBoxContainer.new()
	layout.add_child(header)
	var title:=Label.new()
	title.text="CONVERSA COM "+npc_name.to_upper()
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color",Color("#f2d49b"))
	header.add_child(title)
	var close:=Button.new()
	close.text="✕"
	_style_button(close)
	close.pressed.connect(_end_conversation)
	header.add_child(close)
	conversation_text=Label.new()
	conversation_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	conversation_text.custom_minimum_size.y=85
	conversation_text.add_theme_color_override("font_color",Color("#fff0d4"))
	layout.add_child(conversation_text)
	var categories:=HBoxContainer.new()
	layout.add_child(categories)
	for category in ["Negativa","Neutra","Positiva","Acusa"]:
		_button(categories,category,func():_show_conversation_category(category))
	conversation_choices=VBoxContainer.new()
	conversation_choices.add_theme_constant_override("separation",6)
	layout.add_child(conversation_choices)
	var opening:Dictionary = conversation_system.begin(npc_name)
	_render_conversation(opening)
	_show_conversation_category("Neutra")

func _show_conversation_category(category:String)->void:
	for child in conversation_choices.get_children():child.queue_free()
	var options:Array=[]
	match category:
		"Negativa":options=conversation_system.negative_options
		"Neutra":options=conversation_system.neutral_options
		"Positiva":options=conversation_system.positive_options
		"Acusa":options=conversation_system.accusation_options
	for index in range(4):
		var phrase:String=str(options[index])
		_button(conversation_choices,phrase,func():_choose_conversation(category,index))

func _choose_conversation(category:String,index:int)->void:
	var result:Dictionary=conversation_system.respond(category,index)
	_render_conversation(result)
	if result.get("ended",false) or (category=="Acusa" and index==1):
		get_tree().create_timer(2.0).timeout.connect(_end_conversation)
	else:
		_show_conversation_category("Neutra" if category=="Acusa" else category)

func _render_conversation(result:Dictionary)->void:
	if is_instance_valid(conversation_text):
		conversation_text.text=str(result.get("npc",""))
		_on_notification(conversation_text.text)

func _end_conversation()->void:
	if is_instance_valid(conversation_panel):conversation_panel.queue_free()
	conversation_panel=null
	active_conversation=false
	_update_nearby()


func _build_map(parent: VBoxContainer) -> void:
	_add_menu_line("MAPA DO REINO • visão geral")
	_add_menu_line("Azul: Hyato  |  Rosa: sua Girlfriend  |  Dourado: sua casa")
	var map_frame := PanelContainer.new()
	map_frame.custom_minimum_size = Vector2(470, 330)
	map_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_frame.add_theme_stylebox_override("panel", _panel_style(Color("#263d32"), Color("#c49a55"), 2, 8))
	parent.add_child(map_frame)
	var map := Control.new()
	map.custom_minimum_size = Vector2(450, 310)
	map_frame.add_child(map)
	var terrain := ColorRect.new()
	terrain.color = Color("#718b55")
	terrain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	map.add_child(terrain)
	var water := ColorRect.new()
	water.color = Color("#527f91")
	water.position = Vector2(0, 220)
	water.size = Vector2(450, 22)
	map.add_child(water)
	var map_size := Vector2(450, 310)
	for i in range(200):
		var col := i % 16
		var row := int(i / 16)
		_add_map_dot(map, Vector2(40 + col * 90, 70 + row * 90), map_size, Color("#d9c39b"), Vector2(4,4))
	_add_map_dot(map, Vector2(1440,1160), map_size, Color("#f2c45c"), Vector2(10,10))
	_add_map_dot(map, Vector2(400,300), map_size, Color("#d7e3a2"), Vector2(9,9))
	_add_map_dot(map, Vector2(800,500), map_size, Color("#e6e0c7"), Vector2(9,9))
	_add_map_dot(map, Vector2(1050,700), map_size, Color("#a77a54"), Vector2(9,9))
	_add_map_dot(map, Vector2(1300,300), map_size, Color("#b8a5d8"), Vector2(10,10))
	if is_instance_valid(world_view) and is_instance_valid(world_view.get("player")):
		_add_map_dot(map, world_view.player.global_position, map_size, Color("#5ecbff"), Vector2(11,11))
	if GameState.girlfriend_id != "":
		var girlfriend_position := _find_girlfriend_position()
		if girlfriend_position != Vector2(-1,-1):
			_add_map_dot(map, girlfriend_position, map_size, Color("#ff75aa"), Vector2(10,10))
	var legend := Label.new()
	legend.text = "✦ Mercado   ✦ Praça   ✦ Taverna   ✦ Castelo   ✦ Casa de Hyato"
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(legend)
	if GameState.girlfriend_id != "":
		_add_menu_line("♥ Girlfriend: " + GameState.girlfriend_name)
	else:
		_add_menu_line("♥ Você ainda não tem uma Girlfriend.")

func _add_map_dot(map: Control, world_position: Vector2, map_size: Vector2, color: Color, dot_size: Vector2) -> void:
	var dot := ColorRect.new()
	dot.color = color
	dot.size = dot_size
	var x := clampf(world_position.x / (24.0 * 64.0), 0.0, 1.0)
	var y := clampf(world_position.y / (20.0 * 64.0), 0.0, 1.0)
	dot.position = Vector2(x * map_size.x, y * map_size.y) - dot_size / 2.0
	map.add_child(dot)

func _find_girlfriend_position() -> Vector2:
	if not is_instance_valid(world_view):
		return Vector2(-1,-1)
	for actor in world_view.get("npc_nodes"):
		if is_instance_valid(actor) and str(actor.get("npc_id")) == GameState.girlfriend_id:
			return actor.global_position
	return Vector2(-1,-1)

func _update_daylight(delta: float) -> void:
	if not is_instance_valid(night_overlay):
		return
	var target := Color.WHITE
	if GameState.hour >= 20 or GameState.hour < 5:
		target = Color("#39445f")
	elif GameState.hour >= 18:
		target = Color("#b9a0a0")
	elif GameState.hour < 7:
		target = Color("#c5b9a0")
	night_overlay.color = night_overlay.color.lerp(target, clampf(delta * 1.8, 0.0, 1.0))

func _start_sleep() -> void:
	if GameState.hour < 20:
		_show_message("Você só pode dormir em casa a partir das 20:00.")
		return
	if GameState.is_sleeping or not near_home:
		return
	GameState.is_sleeping = true
	GameState.save_game()
	if is_instance_valid(world_view) and is_instance_valid(world_view.get("player")):
		world_view.player.global_position = Vector2(1440, 1160)
		world_view.player.visible = false
	if is_instance_valid(sleep_button):
		sleep_button.visible = false
	sleep_overlay = ColorRect.new()
	sleep_overlay.color = Color(0.015, 0.02, 0.035, 0.0)
	sleep_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sleep_overlay.z_index = 100
	add_child(sleep_overlay)
	var fade := create_tween()
	fade.tween_property(sleep_overlay, "color:a", 1.0, 1.0)
	await fade.finished
	var zzz := Label.new()
	zzz.text = "Zzz..."
	zzz.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	zzz.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	zzz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	zzz.add_theme_font_size_override("font_size", 48)
	zzz.add_theme_color_override("font_color", Color("#e9e4d7"))
	sleep_overlay.add_child(zzz)
	var pulse := create_tween().set_loops(3)
	pulse.tween_property(zzz, "scale", Vector2(1.18,1.18), 0.45)
	pulse.tween_property(zzz, "scale", Vector2.ONE, 0.45)
	await get_tree().create_timer(3.0).timeout
	GameState.sleep_until_morning()
	if is_instance_valid(world_view) and is_instance_valid(world_view.get("player")):
		world_view.player.global_position = Vector2(1440, 1240)
		world_view.player.visible = true
	GameState.is_sleeping = false
	GameState.save_game()
	var wake := create_tween()
	wake.tween_property(sleep_overlay, "color:a", 0.0, 1.0)
	await wake.finished
	if is_instance_valid(sleep_overlay):
		sleep_overlay.queue_free()
	sleep_overlay = null
	_update_nearby()

func _refresh()->void:
	if not is_instance_valid(clock_label):return
	var period:="manhã" if GameState.hour<12 else ("tarde" if GameState.hour<20 else "noite")
	clock_label.text="Dia %d | %02d:00 | %s" % [GameState.day,GameState.hour,period]
	var stars := int(ceil(float(GameState.health) / 10.0))
	status_label.text="Hyato Corvü, 18 | Vida %s☆ | $%d | Maçãs %d | %s" % ["★".repeat(stars),GameState.coins,GameState.apples,GameState.civil_status]
	if GameState.health <= 25:
		status_label.add_theme_color_override("font_color",Color("#ff5555"))
		for strip in health_warning.get_children(): strip.visible = true
	else:
		status_label.remove_theme_color_override("font_color")
		for strip in health_warning.get_children(): strip.visible = false
	if is_instance_valid(menu_panel): _show_menu_tab(menu_tab)
func _show_message(text:String)->void:
	if is_instance_valid(message_label):message_label.text=text
	_refresh()
func _spawn_ex_girlfriend(_name:String)->void:
	if not is_instance_valid(world_view) or not is_instance_valid(world_view.player):return
	var marker:=ColorRect.new()
	marker.color=Color("#bd6c91")
	marker.size=Vector2(22,34)
	marker.position=world_view.player.position+Vector2(30,0)
	world_view.add_child(marker)
func _show_jail_scene()->void:
	jail_overlay=ColorRect.new()
	jail_overlay.color=Color("#101116")
	jail_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(jail_overlay)
	var text:=Label.new()
	text.text="||||     ||||     ||||\n\nHYATO CORVÜ\nPRESO\n\n7 MESES DEPOIS..."
	text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	text.add_theme_font_size_override("font_size",32)
	jail_overlay.add_child(text)
	get_tree().create_timer(4.0).timeout.connect(_finish_jail)
func _finish_jail()->void:
	GameState.complete_jail_sentence()
	if is_instance_valid(jail_overlay):jail_overlay.queue_free()
	jail_overlay=null
func _save()->void:
	GameState.save_game()
	_show_message("Jogo salvo!")
func _exit_game()->void:
	GameState.history_entries = history_entries.duplicate()
	GameState.save_game()
	get_tree().quit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if is_inside_tree():
			GameState.history_entries = history_entries.duplicate()
			GameState.save_game()

func _add_touch_direction(label_text:String, action:String, point:Vector2)->void:
	var button:=Button.new()
	button.text=label_text
	button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	button.position=point
	button.size=Vector2(48,48)
	button.custom_minimum_size=Vector2(48,48)
	button.add_theme_font_size_override("font_size",22)
	_style_button(button)
	button.button_down.connect(func():Input.action_press(action))
	button.button_up.connect(func():Input.action_release(action))
	add_child(button)

func _show_newspaper(article: String) -> void:
	if is_instance_valid(newspaper_panel):
		newspaper_panel.queue_free()
	newspaper_panel = PanelContainer.new()
	newspaper_panel.set_anchors_preset(Control.PRESET_CENTER)
	newspaper_panel.position = Vector2(-220,-150)
	newspaper_panel.custom_minimum_size = Vector2(440,300)
	newspaper_panel.z_index = 30
	add_child(newspaper_panel)
	var layout := VBoxContainer.new()
	newspaper_panel.add_child(layout)
	var headline := Label.new()
	headline.text = "📰 GAZETA DA VILA"
	headline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	headline.add_theme_font_size_override("font_size",24)
	layout.add_child(headline)
	var portrait := ColorRect.new()
	portrait.color = Color("#77645b")
	portrait.custom_minimum_size = Vector2(90,90)
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	layout.add_child(portrait)
	var story := Label.new()
	story.text = article
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(story)
	var close := Button.new()
	close.text = "Fechar jornal"
	_style_button(close)
	close.pressed.connect(func(): newspaper_panel.queue_free())
	layout.add_child(close)

func show_kiss_scene(skin_id: String) -> void:
	var overlay := ColorRect.new()
	overlay.color = Color(0.04,0.03,0.08,0.97)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 40
	add_child(overlay)
	var layout := VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.add_theme_constant_override("separation", 10)
	overlay.add_child(layout)
	var title := Label.new()
	title.text = "HYATO CORVÜ ♥ BEIJO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	layout.add_child(title)
	var art := TextureRect.new()
	art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	art.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var safe_skin := skin_id if skin_id in ["village_woman_01","village_woman_02","merchant_woman_01","noble_woman_01","guard_woman_01","traveler_woman_01","princess_abbe"] else "village_woman_01"
	var art_path := "res://assets/kiss_scenes/%s.svg" % safe_skin
	if ResourceLoader.exists(art_path):
		art.texture = load(art_path)
	layout.add_child(art)
	var caption := Label.new()
	caption.text = "Cena exclusiva da personagem: " + safe_skin
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(caption)
	var close := Button.new()
	close.text = "Continuar"
	_style_button(close)
	close.pressed.connect(func(): overlay.queue_free())
	layout.add_child(close)


func start_guard_interrogation() -> void:
	if is_instance_valid(conversation_panel):
		conversation_panel.queue_free()
	active_conversation = true
	interaction_bar.visible = false
	conversation_panel = PanelContainer.new()
	conversation_panel.anchor_left = 0.5
	conversation_panel.anchor_right = 0.5
	conversation_panel.anchor_top = 0.5
	conversation_panel.anchor_bottom = 0.5
	conversation_panel.offset_left = -250
	conversation_panel.offset_right = 250
	conversation_panel.offset_top = -170
	conversation_panel.offset_bottom = 170
	conversation_panel.z_index = 45
	conversation_panel.add_theme_stylebox_override("panel", _panel_style(Color("#18231f"), Color("#d0a85e"), 3, 18))
	add_child(conversation_panel)
	var layout := VBoxContainer.new()
	conversation_panel.add_child(layout)
	var heading := Label.new()
	heading.text = "EDRIC, O GUARDA: ONDE VOCÊ ESTEVE?"
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(heading)
	var answers := [
		"Não é da sua conta. Estive sozinho.",
		"Fui para casa e dormi.",
		"Estava na praça... ou talvez no mercado.",
		"Não vi nada e não sei de nada."
	]
	for index in range(answers.size()):
		var answer_index := index
		_button(layout, answers[index], func():
			GameState.respond_to_guard(answer_index)
			_end_conversation()
		)


func _enter_house(house_id: String) -> void:
	if GameState.is_inside_house or not is_instance_valid(world_view) or not is_instance_valid(world_view.player):
		return
	outside_house_position = world_view.player.global_position
	GameState.is_inside_house = true
	world_view.player.visible = false
	interior_overlay = Control.new()
	interior_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	interior_overlay.z_index = 90
	add_child(interior_overlay)
	var shade := ColorRect.new()
	shade.color = Color("#111914")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	interior_overlay.add_child(shade)
	var room := PanelContainer.new()
	room.anchor_left = 0.5
	room.anchor_right = 0.5
	room.anchor_top = 0.5
	room.anchor_bottom = 0.5
	room.offset_left = -360
	room.offset_right = 360
	room.offset_top = -230
	room.offset_bottom = 230
	room.add_theme_stylebox_override("panel", _panel_style(Color("#b58c61"), Color("#e6c18a"), 4, 8))
	interior_overlay.add_child(room)
	var layout := VBoxContainer.new()
	room.add_child(layout)
	var title := Label.new()
	title.text = "INTERIOR • " + house_id.to_upper()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	layout.add_child(title)
	var room_art := Control.new()
	room_art.custom_minimum_size = Vector2(680, 330)
	layout.add_child(room_art)
	var floor := ColorRect.new()
	floor.color = Color("#98734f")
	floor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	room_art.add_child(floor)
	var back_wall := ColorRect.new()
	back_wall.color = Color("#d8b98a")
	back_wall.position = Vector2(0, 0)
	back_wall.size = Vector2(680, 55)
	room_art.add_child(back_wall)
	var bed := ColorRect.new()
	bed.color = Color("#6c4050")
	bed.position = Vector2(65, 115)
	bed.size = Vector2(150, 90)
	room_art.add_child(bed)
	var table := ColorRect.new()
	table.color = Color("#68452e")
	table.position = Vector2(390, 145)
	table.size = Vector2(125, 75)
	room_art.add_child(table)
	var fireplace := ColorRect.new()
	fireplace.color = Color("#45413c")
	fireplace.position = Vector2(560, 65)
	fireplace.size = Vector2(75, 105)
	room_art.add_child(fireplace)
	var exit_button := Button.new()
	exit_button.text = "Sair pela porta"
	_style_button(exit_button)
	exit_button.pressed.connect(_leave_house)
	layout.add_child(exit_button)

func _leave_house() -> void:
	GameState.is_inside_house = false
	if is_instance_valid(world_view) and is_instance_valid(world_view.player):
		world_view.player.global_position = outside_house_position + Vector2(0, 38)
		world_view.player.visible = true
	if is_instance_valid(interior_overlay):
		interior_overlay.queue_free()
	interior_overlay = null
	_update_nearby()
