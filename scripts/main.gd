extends Control
const WORLD_SCRIPT=preload("res://scripts/world_controller.gd")
const TRADE_SCRIPT=preload("res://scripts/apple_trade.gd")
const WITCH_SCRIPT=preload("res://scripts/witch_rumor_system.gd")
const SOCIAL_SCRIPT=preload("res://scripts/social_events.gd")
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
func _ready()->void:
	_setup_input()
	_build_ui()
	world_view=Node2D.new()
	world_view.set_script(WORLD_SCRIPT)
	add_child(world_view)
	move_child(world_view, 1)
	trade_system=TRADE_SCRIPT.new()
	add_child(trade_system)
	trade_system.trade_message.connect(_show_message)
	social_system=SOCIAL_SCRIPT.new()
	add_child(social_system)
	social_system.girlfriend_icon_changed.connect(_set_girlfriend_icon)
	witch_system=WITCH_SCRIPT.new()
	add_child(witch_system)
	witch_system.newspaper_ready.connect(_show_newspaper)
	GameState.state_changed.connect(_refresh)
	GameState.notification_requested.connect(_show_message)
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
	if elapsed>=8.0:
		elapsed=0.0
		GameState.advance_hour()
	_update_nearby()
func _build_ui()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background:=ColorRect.new()
	background.color=Color("#202b25")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var hud:=PanelContainer.new()
	hud.position=Vector2(8,8)
	hud.custom_minimum_size=Vector2(430,72)
	add_child(hud)
	var column:=VBoxContainer.new()
	hud.add_child(column)
	clock_label=Label.new()
	column.add_child(clock_label)
	status_label=Label.new()
	column.add_child(status_label)
	girlfriend_icon=Label.new()
	girlfriend_icon.text="👀 Girlfriend está de olho!"
	girlfriend_icon.position=Vector2(650,12)
	girlfriend_icon.visible=false
	add_child(girlfriend_icon)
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
	add_child(message_label)
	_add_touch_direction("↑", "move_up", Vector2(92, -150))
	_add_touch_direction("↓", "move_down", Vector2(92, -48))
	_add_touch_direction("←", "move_left", Vector2(40, -99))
	_add_touch_direction("→", "move_right", Vector2(144, -99))
	var action_scroll := ScrollContainer.new()
	action_scroll.anchor_left=0.02
	action_scroll.anchor_right=0.98
	action_scroll.anchor_top=0.90
	action_scroll.anchor_bottom=0.99
	action_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO
	action_scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	add_child(action_scroll)
	var actions:=HBoxContainer.new()
	actions.add_theme_constant_override("separation",4)
	actions.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	action_scroll.add_child(actions)
	_button(actions,"Falar",func():_interact("talk"))
	_button(actions,"Beijar",func():_interact("kiss"))
	_button(actions,"Namorar",func():_interact("date"))
	_button(actions,"Bater",func():_interact("hit"))
	_button(actions,"Visitar",func():_interact("visit"))
	_button(actions,"Comprar maçã",GameState.buy_apple)
	_button(actions,"Vender 5",func():trade_system.offer_apple(5))
	_button(actions,"Vender 10",func():trade_system.offer_apple(10))
	_button(actions,"Vender 40",func():trade_system.offer_apple(40))
	_button(actions,"Vender 99",func():trade_system.offer_apple(99))
	_button(actions,"Empréstimo 10",func():social_system.request_loan("loan_shark_01",10))
	_button(actions,"Empréstimo 20",func():social_system.request_loan("loan_shark_01",20))
	_button(actions,"Cobrar",social_system.collect_loan)
	_button(actions,"Aliança",social_system.wear_ring)
	_button(actions,"Dormir",GameState.sleep_until_morning)
	_button(actions,"Status",_show_status)
	_button(actions,"Salvar",_save)
	_button(actions,"Sair",_exit_game)
func _button(parent:Node,text:String,callback:Callable)->void:
	var b:=Button.new()
	b.text=text
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.custom_minimum_size=Vector2(0,44)
	b.pressed.connect(callback)
	parent.add_child(b)
func _update_nearby()->void:
	nearby_npc=null
	if not is_instance_valid(world_view) or not is_instance_valid(world_view.get("player")):return
	var best:=90.0
	var near_woman := false
	for actor in world_view.get("npc_nodes"):
		if is_instance_valid(actor) and actor.get("is_female") and actor.get("npc_id") != GameState.girlfriend_id and world_view.player.global_position.distance_to(actor.global_position) < 115.0:
			near_woman = true
		if not is_instance_valid(actor):continue
		var d:float=world_view.player.global_position.distance_to(actor.global_position)
		if d<best:
			best=d
			nearby_npc=actor
	social_system.check_jealousy(near_woman)
	duplicate_elapsed += get_process_delta_time()
	if duplicate_elapsed >= 3.0:
		duplicate_elapsed = 0.0
		social_system.check_duplicate_skins(world_view.get("npc_nodes"))
func _set_girlfriend_icon(show:bool)->void:
	if is_instance_valid(girlfriend_icon):girlfriend_icon.visible=show
func _interact(action:String)->void:
	if not is_instance_valid(nearby_npc):
		_show_message("Aproxime-se de um NPC para interagir.")
		return
	nearby_npc.call("interact", action)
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
func _show_message(text:String)->void:
	if is_instance_valid(message_label):message_label.text=text
	_refresh()
func _show_status()->void:
	var gf:=GameState.girlfriend_name if GameState.girlfriend_id!="" else "Nenhuma"
	_show_message("Hyato Corvü | 18 anos (fixos) | %s | Girlfriend: %s | Dia %d | Casas: %d" % [GameState.civil_status,gf,GameState.day,GameState.total_houses])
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
	GameState.save_game()
	get_tree().quit()

func _add_touch_direction(label_text:String, action:String, point:Vector2)->void:
	var button:=Button.new()
	button.text=label_text
	button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	button.position=point
	button.size=Vector2(48,48)
	button.add_theme_font_size_override("font_size",22)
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
	close.pressed.connect(func(): overlay.queue_free())
	layout.add_child(close)
