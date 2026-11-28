extends Area2D
var npc_id:=""
var npc_name:="Moradora"
var skin_id:="village_woman_01"
var is_female:=true
var interaction:Node
func configure(id:String,display_name:String,appearance_id:String,female:bool=true)->void:
	npc_id=id
	npc_name=display_name
	skin_id=appearance_id
	is_female=female
func _ready()->void:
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
	GameState.notification_requested.emit("Cena de beijo solicitada: Hyato + skin %s. Falta conectar a ilustração final dessa skin." % appearance)
