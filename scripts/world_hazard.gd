extends Area2D
var damage_amount := 12
var cooldown := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if cooldown or body.name != "HyatoCorvu":
		return
	cooldown = true
	var social = get_tree().get_first_node_in_group("social_system")
	if social:
		social.damage(damage_amount, "queda ou armadilha")
	else:
		GameState.health = maxi(0, GameState.health - damage_amount)
		GameState.state_changed.emit()
	GameState.notification_requested.emit("Cuidado com o terreno! Hyato tropeçou e perdeu vida.")
	await get_tree().create_timer(2.0).timeout
	cooldown = false
