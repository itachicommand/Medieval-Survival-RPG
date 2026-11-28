extends Node2D
const TILE := 64
const NPC_SCENE := preload("res://scenes/NPC.tscn")
var player: CharacterBody2D
var npc_nodes: Array[Node] = []
var unique_spawned := {}
func _ready() -> void:
	_build_world()
	_spawn_player()
	_spawn_villagers()
	_spawn_princess_once()
	_spawn_special_npcs()
	_spawn_hazards()
	_spawn_trees()
	_spawn_home()
func _build_world() -> void:
	var ground := ColorRect.new()
	ground.color=Color("#718b55")
	ground.position=Vector2.ZERO
	ground.size=Vector2(24*TILE,20*TILE)
	add_child(ground)
	for i in range(200):
		var col := i % 16
		var row := int(i / 16)
		var house := ColorRect.new()
		house.name="House_%03d" % (i+1)
		house.color=Color("#9b704b") if i%3 else Color("#b18a5b")
		house.position=Vector2(40+col*90,70+row*90)
		house.size=Vector2(54,42)
		add_child(house)
		var door := Area2D.new()
		door.name = "HouseDoor_%03d" % (i + 1)
		door.add_to_group("house_door")
		door.set_meta("house_id", "house_%03d" % (i + 1))
		door.position = house.position + Vector2(27, 54)
		var door_shape := CollisionShape2D.new()
		var door_circle := CircleShape2D.new()
		door_circle.radius = 28
		door_shape.shape = door_circle
		door.add_child(door_shape)
		add_child(door)
		var obstacle := StaticBody2D.new()
		obstacle.name = "HouseCollision_%03d" % (i + 1)
		obstacle.position = house.position + house.size / 2.0
		var obstacle_shape := CollisionShape2D.new()
		var obstacle_rect := RectangleShape2D.new()
		obstacle_rect.size = house.size
		obstacle_shape.shape = obstacle_rect
		obstacle.add_child(obstacle_shape)
		add_child(obstacle)
		var roof := ColorRect.new()
		roof.color=Color("#593b32")
		roof.position=house.position+Vector2(-5,-10)
		roof.size=Vector2(64,14)
		add_child(roof)
	GameState.total_houses=200
func _spawn_player() -> void:
	player=CharacterBody2D.new()
	player.name="HyatoCorvu"
	player.add_to_group("world_player")
	player.position=GameState.player_world_position
	var body:=ColorRect.new()
	body.color=Color("#29334c")
	body.position=Vector2(-12,-18)
	body.size=Vector2(24,36)
	player.add_child(body)
	var player_shape := CollisionShape2D.new()
	var player_circle := CircleShape2D.new()
	player_circle.radius = 12
	player_shape.shape = player_circle
	player.add_child(player_shape)
	player.set_script(load("res://scripts/player_controller.gd"))
	add_child(player)
	var camera:=Camera2D.new()
	camera.position_smoothing_enabled=true
	camera.position_smoothing_speed=5.0
	player.add_child(camera)
	camera.make_current()
func _spawn_villagers() -> void:
	# 80 moradores comuns, distribuídos por toda a vila.
	var names := [
		"Aveline", "Breno", "Celina", "Dário", "Elena", "Fiora", "Gael", "Helena", "Ivo", "Júlia",
		"Klaus", "Lívia", "Maíra", "Nicolas", "Odette", "Pietro", "Quésia", "Ravi", "Selene", "Tobias",
		"Ursula", "Valentim", "Willa", "Xavier", "Yara", "Zeno", "Amélia", "Baltazar", "Clara", "Dante",
		"Estela", "Felipe", "Greta", "Hugo", "Isadora", "Jonas", "Kiara", "Leon", "Mirela", "Nuno",
		"Olívia", "Pascal", "Rosa", "Samuel", "Teresa", "Ulric", "Violeta", "Wesley", "Alina", "Bento",
		"Catarina", "Dimitri", "Eloá", "Frederico", "Glória", "Heitor", "Inês", "Joaquim", "Lorenzo", "Marta",
		"Noah", "Orlando", "Penélope", "Raul", "Sofia", "Tomás", "Valéria", "William", "Yasmin", "Zara",
		"Adelaide", "Bernardo", "Cecília", "Domênico", "Emília", "Flávio", "Guilherme", "Luna", "Marina", "Otávio"
	]
	var female_skins := ["village_woman_01", "village_woman_02", "merchant_woman_01", "noble_woman_01"]
	var male_skins := ["village_man_01", "merchant_man_01"]
	for i in range(names.size()):
		var actor = NPC_SCENE.instantiate()
		var female := i % 3 != 2
		var skin: String = female_skins[randi_range(0, female_skins.size() - 1)] if female else male_skins[randi_range(0, male_skins.size() - 1)]
		var npc_id := "villager_%03d" % (i + 1)
		if GameState.dead_npc_ids.has(npc_id):
			continue
		var display_name: String = names[i]
		var saved: Dictionary = GameState.npc_snapshots.get(npc_id, {})
		if not saved.is_empty():
			display_name = str(saved.get("name", display_name))
			skin = str(saved.get("skin_id", skin))
			female = bool(saved.get("is_female", female))
		actor.call("configure", npc_id, display_name, skin, female)
		# Grade de 10 colunas por 8 fileiras para espalhar os moradores pelo mapa.
		var spawn_position := Vector2(180.0 + float(i % 10) * 205.0, 160.0 + float(int(i / 10)) * 140.0)
		actor.position = Vector2(float(saved.get("x", spawn_position.x)), float(saved.get("y", spawn_position.y)))
		add_child(actor)
		npc_nodes.append(actor)
func _spawn_princess_once() -> void:
	if unique_spawned.has("princess_abbe"): return
	var princess=NPC_SCENE.instantiate()
	var princess_saved: Dictionary = GameState.npc_snapshots.get("princess_abbe", {})
	princess.call("configure","princess_abbe","Princesa Abbe","princess_abbe",true)
	princess.position=Vector2(float(princess_saved.get("x",1450)),float(princess_saved.get("y",420)))
	princess.set_meta("unique_character",true)
	add_child(princess)
	npc_nodes.append(princess)
	unique_spawned["princess_abbe"]=princess
func get_npc_count_by_skin(target_skin:String)->int:
	var total:=0
	for actor in npc_nodes:
		if is_instance_valid(actor) and actor.skin_id==target_skin: total+=1
	return total

func _spawn_hazards() -> void:
	var points := [Vector2(520,360), Vector2(1050,760), Vector2(1720,520), Vector2(1280,1080)]
	for i in range(points.size()):
		var hazard := Area2D.new()
		hazard.name = "WorldHazard_%02d" % (i + 1)
		hazard.set_script(load("res://scripts/world_hazard.gd"))
		hazard.position = points[i]
		hazard.collision_layer = 0
		hazard.collision_mask = 1
		var pit := ColorRect.new()
		pit.color = Color("#403a32")
		pit.position = Vector2(-22,-14)
		pit.size = Vector2(44,28)
		hazard.add_child(pit)
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 22
		shape.shape = circle
		hazard.add_child(shape)
		add_child(hazard)

func _spawn_trees() -> void:
	var points := [
		Vector2(115,310), Vector2(280,390), Vector2(460,250), Vector2(760,210),
		Vector2(980,360), Vector2(1190,250), Vector2(1510,330), Vector2(1800,260),
		Vector2(2100,410), Vector2(350,900), Vector2(700,1040), Vector2(980,930),
		Vector2(1450,900), Vector2(1750,1050), Vector2(2050,900), Vector2(2220,650),
		Vector2(570,650), Vector2(1320,620), Vector2(1900,720), Vector2(820,520)
	]
	for i in range(points.size()):
		var tree := Node2D.new()
		tree.name = "Tree_%02d" % (i + 1)
		tree.position = points[i]
		var trunk := ColorRect.new()
		trunk.color = Color("#70452d")
		trunk.position = Vector2(-7,2)
		trunk.size = Vector2(14,30)
		tree.add_child(trunk)
		var crown := Polygon2D.new()
		crown.color = Color("#285c36") if i % 2 == 0 else Color("#367344")
		crown.polygon = PackedVector2Array([
			Vector2(0,-42), Vector2(30,-12), Vector2(20,18),
			Vector2(-20,18), Vector2(-30,-12)
		])
		tree.add_child(crown)
		var shadow := StaticBody2D.new()
		shadow.name = "TreeCollision"
		var collision := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 15
		collision.shape = circle
		collision.position = Vector2(0,12)
		shadow.add_child(collision)
		tree.add_child(shadow)
		add_child(tree)

func _spawn_home() -> void:
	var home := Node2D.new()
	home.name = "HyatoHome"
	home.position = Vector2(1440, 1160)
	home.add_to_group("player_home")
	var walls := ColorRect.new()
	walls.color = Color("#c49a70")
	walls.position = Vector2(-42, -30)
	walls.size = Vector2(84, 60)
	home.add_child(walls)
	var roof := Polygon2D.new()
	roof.color = Color("#633d35")
	roof.polygon = PackedVector2Array([Vector2(-50,-30), Vector2(0,-66), Vector2(50,-30)])
	home.add_child(roof)
	var door := ColorRect.new()
	door.color = Color("#493126")
	door.position = Vector2(-9, 2)
	door.size = Vector2(18, 28)
	home.add_child(door)
	var label := Label.new()
	label.text = "CASA DE HYATO"
	label.position = Vector2(-60, 42)
	label.add_theme_font_size_override("font_size", 12)
	home.add_child(label)
	add_child(home)
	var collision := StaticBody2D.new()
	collision.position = home.position + Vector2(0, -4)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(84, 42)
	shape.shape = rect
	collision.add_child(shape)
	add_child(collision)

func _spawn_special_npcs() -> void:
	var definitions := [
		{"id":"beggar_marta","name":"Marta","skin":"village_woman_02","female":true,"role":"beggar","position":Vector2(850,500)},
		{"id":"farmer_lina","name":"Lina","skin":"village_woman_01","female":true,"role":"farmer","position":Vector2(350,900)},
		{"id":"blacksmith_helga","name":"Helga","skin":"guard_woman_01","female":true,"role":"blacksmith","position":Vector2(620,350)},
		{"id":"witch_morwen","name":"Morwen","skin":"witch_morwen","female":true,"role":"witch","position":Vector2(2150,1080)},
		{"id":"guard_edric","name":"Edric","skin":"merchant_man_01","female":false,"role":"guard","position":Vector2(2050,500)},
		{"id":"noble_isolde","name":"Lady Isolde","skin":"noble_woman_01","female":true,"role":"noble","position":Vector2(1450,300)}
	]
	for data in definitions:
		if GameState.dead_npc_ids.has(data.id):
			continue
		var actor = NPC_SCENE.instantiate()
		actor.call("configure", data.id, data.name, data.skin, data.female)
		actor.set_meta("special_role", data.role)
		actor.set_meta("unique_character", true)
		actor.position = Vector2(randf_range(1750.0, 2200.0), randf_range(900.0, 1180.0)) if data.id == "witch_morwen" else data.position
		add_child(actor)
		npc_nodes.append(actor)


func replace_npc_after_death(dead_actor: Node) -> void:
	if not is_instance_valid(dead_actor):
		return
	var player_position := player.global_position if is_instance_valid(player) else Vector2(768, 640)
	var replacement_names := ["Alaric", "Bruna", "Cecília", "Dorian", "Eloise", "Fabian", "Giselle", "Henrik", "Irene", "Julian", "Katia", "Leopold", "Mireya", "Nestor", "Oriana", "Pavel", "Quint", "Rosalind", "Silas", "Talia"]
	var female_skins := ["village_woman_01", "village_woman_02", "merchant_woman_01", "noble_woman_01"]
	var male_skins := ["village_man_01", "merchant_man_01"]
	var female := randf() < 0.67
	var skin: String = female_skins[randi_range(0, female_skins.size() - 1)] if female else male_skins[randi_range(0, male_skins.size() - 1)]
	var replacement_id := "replacement_%d_%d" % [GameState.day, randi()]
	while GameState.dead_npc_ids.has(replacement_id) or GameState.npc_snapshots.has(replacement_id):
		replacement_id = "replacement_%d_%d" % [GameState.day, randi()]
	var spawn_position := _find_distant_spawn_position(player_position)
	var replacement = NPC_SCENE.instantiate()
	replacement.call("configure", replacement_id, replacement_names[randi_range(0, replacement_names.size() - 1)], skin, female)
	replacement.position = spawn_position
	add_child(replacement)
	npc_nodes.append(replacement)
	dead_actor.queue_free()
	GameState.notification_requested.emit("A vila recebeu um novo morador, vindo de uma região distante.")
	GameState.save_game()

func _find_distant_spawn_position(player_position: Vector2) -> Vector2:
	var candidate := Vector2.ZERO
	for attempt in range(50):
		candidate = Vector2(randf_range(80.0, 1450.0), randf_range(80.0, 1200.0))
		if candidate.distance_to(player_position) < 650.0:
			continue
		var occupied := false
		for actor in npc_nodes:
			if is_instance_valid(actor) and actor.global_position.distance_to(candidate) < 90.0:
				occupied = true
				break
		if not occupied:
			return candidate
	return Vector2(80.0, 80.0) if player_position.distance_to(Vector2(80.0, 80.0)) >= 650.0 else Vector2(1450.0, 1200.0)
