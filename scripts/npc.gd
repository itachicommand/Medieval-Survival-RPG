extends Area2D

var npc_id := ""
var npc_name := "Moradora"
var skin_id := "village_woman_01"
var is_female := true
var interaction
var home_position := Vector2.ZERO
var routine_target := Vector2.ZERO
var wander_target := Vector2.ZERO
var routine_phase := -1
var wander_timer := 0.0
var move_speed := 24.0

func configure(id: String, display_name: String, appearance_id: String, female: bool = true) -> void:
	npc_id = id
	npc_name = display_name
	skin_id = appearance_id
	is_female = female

func _ready() -> void:
	add_to_group("persistent_npc")
	var spawn_home_position := position
	var saved: Dictionary = GameState.npc_snapshots.get(npc_id, {})
	if not saved.is_empty():
		position = Vector2(float(saved.get("x", position.x)), float(saved.get("y", position.y)))
	home_position = spawn_home_position
	_choose_routine_target(true)
	var body := ColorRect.new()
	body.color = Color("#b8b9c8") if is_female else Color("#a17b55")
	body.position = Vector2(-10, -15)
	body.size = Vector2(20, 30)
	add_child(body)
	var label := Label.new()
	label.text = npc_name
	label.position = Vector2(-42, -38)
	label.add_theme_font_size_override("font_size", 10)
	add_child(label)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 24
	shape.shape = circle
	add_child(shape)
	var blocker := StaticBody2D.new()
	blocker.name = "NPCBlocker"
	var blocker_shape := CollisionShape2D.new()
	var blocker_circle := CircleShape2D.new()
	blocker_circle.radius = 11
	blocker_shape.shape = blocker_circle
	blocker.add_child(blocker_shape)
	add_child(blocker)
	interaction = load("res://scripts/npc_interaction.gd").new()
	interaction.configure(npc_id, npc_name, skin_id, is_female)
	add_child(interaction)
	interaction.dialogue_requested.connect(func(t): GameState.notification_requested.emit(t))
	interaction.npc_reacted.connect(func(_id, t): GameState.notification_requested.emit(t))
	interaction.kiss_scene_requested.connect(_kiss_scene)

func interact(action: String) -> void:
	var role := str(get_meta("special_role", ""))
	if action == "talk" and role == "witch":
		GameState.start_petrification()
		return
	if action == "talk" and role == "beggar":
		GameState.notification_requested.emit("Marta: Uma moedinha, viajante? A vila anda cheia de histórias...")
		return
	if action == "talk" and role == "farmer":
		GameState.notification_requested.emit("Lina: A colheita está boa hoje. Volte antes do anoitecer.")
		return
	if action == "talk" and role == "blacksmith":
		GameState.notification_requested.emit("Helga: Uma faca custa 77 moedas. Escolha Comprar para adquirir.")
		return
	if action == "talk" and role == "guard":
		get_tree().call_group("game_ui", "start_guard_interrogation")
		return
	if action == "talk" and role == "noble":
		GameState.notification_requested.emit("Lady Isolde: A corte está cheia de rumores hoje.")
		return
	match action:
		"talk": interaction.talk()
		"kiss": interaction.kiss()
		"date": interaction.ask_for_relationship()
		"hit": interaction.hit()
		"visit": interaction.visit_as_girlfriend()

func _kiss_scene(_id: String, appearance: String) -> void:
	get_tree().call_group("game_ui", "show_kiss_scene", appearance)

func _process(delta: float) -> void:
	var role := str(get_meta("special_role", ""))
	if role != "":
		var should_be_visible := true
		match role:
			"beggar": should_be_visible = GameState.hour >= 6 and GameState.hour < 22
			"farmer": should_be_visible = GameState.hour >= 6 and GameState.hour < 18
			"blacksmith": should_be_visible = GameState.hour >= 8 and GameState.hour < 18
			"witch": should_be_visible = GameState.hour == 4
			"guard": should_be_visible = GameState.hour >= 20 or GameState.hour < 5
			"noble": should_be_visible = GameState.hour >= 10 and GameState.hour < 20
		visible = should_be_visible
		monitoring = should_be_visible
		if role == "witch" and should_be_visible:
			var player := get_tree().get_first_node_in_group("world_player")
			if is_instance_valid(player) and player.global_position.distance_to(global_position) <= 95.0:
				GameState.start_petrification()
		if role == "guard" and should_be_visible:
			wander_timer -= delta
			if wander_timer <= 0.0:
				wander_target = home_position + Vector2(randf_range(-150.0, 150.0), randf_range(-110.0, 110.0))
				wander_timer = randf_range(3.0, 6.0)
			global_position = global_position.move_toward(wander_target, move_speed * delta)
			return
	if GameState.is_in_jail or GameState.is_sleeping or GameState.is_petrified:
		return
	var phase := _get_routine_phase()
	if phase != routine_phase:
		_choose_routine_target(true)
	wander_timer -= delta
	if wander_timer <= 0.0:
		_choose_routine_target(false)
	var destination := wander_target
	if global_position.distance_to(routine_target) > 105.0:
		destination = routine_target
	var step := move_speed * delta
	global_position = global_position.move_toward(destination, step)

func _get_routine_phase() -> int:
	if GameState.hour >= 18 or GameState.hour < 6:
		return 2 # Recolher-se em casa.
	if GameState.hour < 12:
		return 0 # Trabalho pela manhã.
	return 1 # Movimento pela praça à tarde.

func _choose_routine_target(force_phase: bool) -> void:
	var phase := _get_routine_phase()
	if force_phase or phase != routine_phase:
		routine_phase = phase
		match phase:
			0:
				routine_target = home_position + Vector2(55.0, 20.0)
			1:
				var id_offset := float(abs(npc_id.hash()) % 7) * 18.0
				routine_target = home_position + Vector2(-65.0 + id_offset, 45.0)
			_:
				routine_target = home_position
	wander_timer = randf_range(3.0, 7.0)
	if phase == 2:
		wander_target = routine_target
	else:
		wander_target = routine_target + Vector2(randf_range(-32.0, 32.0), randf_range(-24.0, 24.0))
