extends Area2D
var npc_id:=""
var npc_name:="Moradora"
var skin_id:="village_woman_01"
var is_female:=true
var interaction
var wander_timer := 0.0
var wander_direction := Vector2.ZERO
var home_position := Vector2.ZERO
func configure(id:String,display_name:String,appearance_id:String,female:bool=true)->void:
	npc_id=id
	npc_name=display_name
	skin_id=appearance_id
	is_female=female
func _ready()->void:
	add_to_group("persistent_npc")
	var saved: Dictionary = GameState.npc_snapshots.get(npc_id, {})
	if not saved.is_empty():
		position = Vector2(float(saved.get("x", position.x)), float(saved.get("y", position.y)))
	home_position = position
	wander_timer = randf_range(1.0, 4.0)
	var body:=ColorRect.new()
	body.color=Color("#b8b9c8") if is_female else Color("#a17b55")
	body.position=Vector2(-10,-15)
	body.size=Vector2(20,30)
	add_child(body)
	var label:=Label.new()
	label.text=npc_name
	label.position=Vector2(-42,-38)
	label.add_theme_font_size_override("font_size",10)
	add_child(label)
	var shape:=CollisionShape2D.new()
	var circle:=CircleShape2D.new()
	circle.radius=24
	shape.shape=circle
	add_child(shape)
	var blocker := StaticBody2D.new()
	blocker.name = "NPCBlocker"
	var blocker_shape := CollisionShape2D.new()
	var blocker_circle := CircleShape2D.new()
	blocker_circle.radius = 11
	blocker_shape.shape = blocker_circle
	blocker.add_child(blocker_shape)
	add_child(blocker)
	interaction=load("res://scripts/npc_interaction.gd").new()
	interaction.configure(npc_id,npc_name,skin_id,is_female)
	add_child(interaction)
	interaction.dialogue_requested.connect(func(t):GameState.notification_requested.emit(t))
	interaction.npc_reacted.connect(func(_id,t):GameState.notification_requested.emit(t))
	interaction.kiss_scene_requested.connect(_kiss_scene)
func interact(action:String)->void:
	match action:
		"talk":interaction.talk()
		"kiss":interaction.kiss()
		"date":interaction.ask_for_relationship()
		"hit":interaction.hit()
		"visit":interaction.visit_as_girlfriend()
func _kiss_scene(_id:String,appearance:String)->void:
	get_tree().call_group("game_ui", "show_kiss_scene", appearance)

func _process(delta: float) -> void:
	wander_timer -= delta
	if wander_timer <= 0.0:
		wander_timer = randf_range(2.0, 5.0)
		wander_direction = Vector2(randf_range(-1.0,1.0),randf_range(-1.0,1.0)).normalized()
	if global_position.distance_to(home_position) > 115.0:
		wander_direction = (home_position - global_position).normalized()
	position += wander_direction * 18.0 * delta
