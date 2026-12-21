extends CharacterBody2D

@export var move_speed: float = 205.0
@export var joystick_radius: float = 78.0

var touch_origin := Vector2.ZERO
var touch_position := Vector2.ZERO
var active_touch := -1
var move_input := Vector2.ZERO
var facing := Vector2.DOWN
var walk_phase := 0.0

const CLOAK := Color(0.20, 0.25, 0.24)
const CLOAK_LIGHT := Color(0.31, 0.36, 0.33)
const LEATHER := Color(0.31, 0.20, 0.12)
const SKIN := Color(0.66, 0.52, 0.39)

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
		if event.pressed and event.position.x < viewport_width * 0.55 and active_touch == -1:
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
	var moving := velocity.length() > 5.0
	var bob := absf(sin(walk_phase)) * 2.2 if moving else 0.0
	var leg_swing := sin(walk_phase) * 4.0 if moving else 0.0

	# Тень и ноги
	_draw_ellipse(Vector2(0, 13), Vector2(18, 7), Color(0.025, 0.025, 0.02, 0.58))
	draw_line(Vector2(-5, 5-bob), Vector2(-7-leg_swing, 14), LEATHER.darkened(0.2), 5.0)
	draw_line(Vector2(5, 5-bob), Vector2(7+leg_swing, 14), LEATHER.darkened(0.2), 5.0)
	draw_line(Vector2(-7-leg_swing, 13), Vector2(-10-leg_swing, 16), Color(0.12,0.10,0.08), 5.0)
	draw_line(Vector2(7+leg_swing, 13), Vector2(10+leg_swing, 16), Color(0.12,0.10,0.08), 5.0)

	# Плащ с объёмными складками
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9,-10-bob), Vector2(9,-10-bob), Vector2(14,10),
		Vector2(7,17), Vector2(-8,17), Vector2(-14,9)
	]), CLOAK.darkened(0.25))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8,-10-bob), Vector2(7,-10-bob), Vector2(10,8),
		Vector2(5,14), Vector2(-7,14), Vector2(-11,7)
	]), CLOAK)
	draw_line(Vector2(-6,-4-bob), Vector2(-8,10), CLOAK_LIGHT, 2.0)
	draw_line(Vector2(5,-3-bob), Vector2(8,9), Color(0.12,0.17,0.16), 2.0)

	# Ремень, пряжка и сумка
	draw_line(Vector2(-8,2-bob), Vector2(8,4-bob), LEATHER, 3.0)
	draw_rect(Rect2(Vector2(-2,1-bob), Vector2(5,5)), Color(0.69,0.53,0.29))
	draw_rect(Rect2(Vector2(9,1-bob), Vector2(6,9)), LEATHER.darkened(0.1))
	draw_line(Vector2(10,2-bob), Vector2(14,2-bob), Color(0.53,0.37,0.22), 1.0)

	# Руки и перчатки
	draw_line(Vector2(-9,-6-bob), Vector2(-13,3-bob), CLOAK_LIGHT, 5.0)
	draw_line(Vector2(9,-6-bob), Vector2(13,3-bob), CLOAK_LIGHT, 5.0)
	draw_circle(Vector2(-13,4-bob), 3.0, LEATHER)
	draw_circle(Vector2(13,4-bob), 3.0, LEATHER)

	# Голова, капюшон и лицо
	draw_circle(Vector2(0,-15-bob), 9.0, Color(0.10,0.12,0.11))
	draw_circle(Vector2(0,-15-bob), 6.5, SKIN)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8,-17-bob), Vector2(-5,-25-bob), Vector2(3,-27-bob),
		Vector2(9,-20-bob), Vector2(7,-16-bob), Vector2(-7,-16-bob)
	]), CLOAK_LIGHT)
	draw_line(Vector2(-5,-17-bob), Vector2(5,-17-bob), Color(0.12,0.13,0.12), 2.0)
	draw_circle(Vector2(2,-14-bob), 1.0, Color(0.12,0.10,0.08))

	# Небольшой ворот и застёжка
	draw_line(Vector2(-5,-9-bob), Vector2(0,-4-bob), Color(0.55,0.43,0.29), 2.0)
	draw_circle(Vector2(1,-5-bob), 1.5, Color(0.78,0.62,0.34))

	_draw_joystick()

func _draw_joystick() -> void:
	var canvas_inverse := get_global_transform_with_canvas().affine_inverse()
	var screen_center := Vector2(112.0, get_viewport_rect().size.y - 112.0)
	var center := canvas_inverse * screen_center
	var knob_screen := screen_center
	if active_touch != -1:
		knob_screen = screen_center + (touch_position - touch_origin).limit_length(joystick_radius)
	var knob := canvas_inverse * knob_screen
	draw_circle(center, 53.0, Color(0.04,0.05,0.05,0.34))
	draw_arc(center, 53.0, 0.0, TAU, 48, Color(0.78,0.72,0.58,0.55), 2.0)
	draw_circle(knob, 22.0, Color(0.72,0.65,0.50,0.62))
	draw_arc(knob, 22.0, 0.0, TAU, 32, Color(0.95,0.88,0.72,0.78), 2.0)

func _draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(25):
		var angle := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle)*radius.x, sin(angle)*radius.y))
	draw_colored_polygon(points, color)
