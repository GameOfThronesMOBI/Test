extends CharacterBody2D

@export var move_speed: float = 205.0
@export var joystick_radius: float = 78.0

var touch_origin := Vector2.ZERO
var touch_position := Vector2.ZERO
var active_touch := -1
var move_input := Vector2.ZERO
var facing := Vector2.DOWN
var walk_phase := 0.0

func _ready() -> void:
	z_index = 20
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 13.0
	collision.shape = shape
	add_child(collision)

func _physics_process(delta: float) -> void:
	var keyboard := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := keyboard if keyboard.length() > 0.1 else move_input
	velocity = direction * move_speed
	if direction.length() > 0.08:
		facing = direction.normalized()
		walk_phase += delta * 11.0
	else:
		walk_phase = 0.0
	move_and_slide()
	queue_redraw()

func _input(event: InputEvent) -> void:
	var viewport_width := get_viewport_rect().size.x
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x < viewport_width * 0.52 and active_touch == -1:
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
	move_input = ((touch_position - touch_origin) / joystick_radius).limit_length(1.0)

func _draw() -> void:
	var bob := absf(sin(walk_phase)) * 2.0 if velocity.length() > 5.0 else 0.0
	# Тень, плащ, голова и направление взгляда — временная детализированная модель.
	_draw_ellipse(Vector2(0,12),Vector2(17,8),Color(0.025,0.025,0.02,0.55))
	draw_colored_polygon(PackedVector2Array([Vector2(-11,-5-bob),Vector2(10,-5-bob),Vector2(14,15),Vector2(-13,15)]),Color(0.22,0.25,0.23))
	draw_colored_polygon(PackedVector2Array([Vector2(-8,-8-bob),Vector2(8,-8-bob),Vector2(10,9),Vector2(-10,9)]),Color(0.39,0.31,0.22))
	draw_circle(Vector2(0,-13-bob),8.0,Color(0.65,0.54,0.41))
	draw_arc(Vector2(0,-15-bob),8.5,PI,TAU,16,Color(0.18,0.15,0.12),4.0)
	draw_line(Vector2.ZERO,facing*17.0,Color(0.82,0.73,0.55),2.0)

func _draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(25):
		var angle := TAU*float(i)/24.0
		points.append(center+Vector2(cos(angle)*radius.x,sin(angle)*radius.y))
	draw_colored_polygon(points,color)
