extends Control
signal direction_changed(direction: Vector2)
var active_finger := -1
var direction := Vector2.ZERO
var knob := Vector2.ZERO
const RADIUS := 48.0
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()
func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and active_finger == -1:
			active_finger = event.index
			_update_stick(event.position)
		elif not event.pressed and event.index == active_finger:
			active_finger = -1
			direction = Vector2.ZERO
			knob = Vector2.ZERO
			direction_changed.emit(direction)
			queue_redraw()
	elif event is InputEventScreenDrag and event.index == active_finger:
		_update_stick(event.position)
func _update_stick(point: Vector2) -> void:
	var delta := point - size * 0.5
	knob = delta.limit_length(RADIUS)
	direction = knob / RADIUS
	direction_changed.emit(direction)
	queue_redraw()
func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, RADIUS, Color(0.08,0.10,0.12,0.50))
	draw_arc(center, RADIUS, 0.0, TAU, 48, Color(0.85,0.85,0.85,0.50), 2.0)
	draw_circle(center + knob, 21.0, Color(0.72,0.76,0.80,0.50))
	draw_arc(center + knob, 21.0, 0.0, TAU, 32, Color(1,1,1,0.50), 2.0)
