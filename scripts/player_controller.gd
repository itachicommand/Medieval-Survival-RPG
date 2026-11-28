extends CharacterBody2D
const SPEED:=230.0
func _physics_process(_delta:float)->void:
	if GameState.is_in_jail or GameState.is_sleeping or GameState.is_petrified or GameState.is_inside_house:
		velocity=Vector2.ZERO
		return
	var direction:=Input.get_vector("move_left","move_right","move_up","move_down")
	velocity=direction*SPEED
	move_and_slide()
	position.x=clampf(position.x,16.0,24.0*64.0-16.0)
	position.y=clampf(position.y,16.0,20.0*64.0-16.0)
