extends CharacterBody2D

@export var move_speed: float = 220.0
@export var joystick_radius: float = 82.0

var touch_origin: Vector2 = Vector2.ZERO
var touch_position: Vector2 = Vector2.ZERO
var active_touch: int = -1
var move_input: Vector2 = Vector2.ZERO
var facing: Vector2 = Vector2.DOWN

func _ready() -> void:
	z_index = 10
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 15.0
	collision.shape = shape
	add_child(collision)

func _physics_process(_delta: float) -> void:
	var keyboard := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := keyboard if keyboard.length() > 0.1 else move_input
	velocity = direction.normalized() * move_speed
	if direction.length() > 0.1:
		facing = direction.normalized()
	move_and_slide()
	queue_redraw()

func _input(event: InputEvent) -> void:
	var viewport_size := get_viewport_rect().size
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x < viewport_size.x * 0.48 and active_touch == -1:
			active_touch = event.index
			touch_origin = event.position
			touch_position = event.position
			_update_touch_vector()
		elif not event.pressed and event.index == active_touch:
			active_touch = -1
			move_input = Vector2.ZERO
			queue_redraw()
	elif event is InputEventScreenDrag and event.index == active_touch:
		touch_position = event.position
		_update_touch_vector()
		queue_redraw()

func _update_touch_vector() -> void:
	var offset := touch_position - touch_origin
	move_input = (offset / joystick_radius).limit_length(1.0)

func _draw() -> void:
	# Временная фигура персонажа; позже заменим 16-направленным спрайтом.
	draw_ellipse(Vector2(0, 12), Vector2(17, 8), Color(0.04, 0.04, 0.04, 0.45))
	draw_circle(Vector2.ZERO, 13.0, Color(0.25, 0.29, 0.28))
	draw_circle(Vector2(0, -3), 8.0, Color(0.63, 0.57, 0.45))
	draw_line(Vector2.ZERO, facing * 19.0, Color(0.83, 0.75, 0.58), 3.0)
	if active_touch != -1:
		var local_origin := to_local(touch_origin)
		var local_knob := to_local(touch_position)
		draw_arc(local_origin, joystick_radius, 0, TAU, 48, Color(0.8, 0.8, 0.8, 0.45), 3.0)
		draw_circle(local_knob, 17.0, Color(0.85, 0.82, 0.72, 0.65))

func draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(25):
		var angle := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	draw_colored_polygon(points, color)
