extends CharacterBody2D

@export var move_speed: float = 205.0
@export var joystick_radius: float = 78.0

var touch_origin := Vector2.ZERO
var touch_position := Vector2.ZERO
var active_touch := -1
var move_input := Vector2.ZERO
var facing := Vector2.DOWN
var walk_phase := 0.0
var character_sprite: Sprite2D
var working := false

const CLOAK := Color(0.20, 0.25, 0.24)
const CLOAK_LIGHT := Color(0.31, 0.36, 0.33)
const LEATHER := Color(0.31, 0.20, 0.12)
const SKIN := Color(0.66, 0.52, 0.39)
const PEASANT_IDLE: Texture2D = preload("res://assets/sprites/peasant_idle.svg")
const PEASANT_HOE: Texture2D = preload("res://assets/sprites/peasant_hoe.svg")

func _ready() -> void:
	z_index = 20
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 13.0
	collision.shape = shape
	add_child(collision)
	character_sprite = Sprite2D.new()
	character_sprite.name = "PeasantArtwork"
	character_sprite.texture = PEASANT_IDLE
	character_sprite.position = Vector2(0, -43)
	character_sprite.scale = Vector2(0.78, 0.78)
	character_sprite.z_index = 1
	add_child(character_sprite)

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		working = not working
	var keyboard := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := keyboard if keyboard.length() > 0.1 else move_input
	velocity = direction * move_speed
	if direction.length() > 0.08:
		facing = direction.normalized()
		walk_phase += delta * 11.0
	else:
		walk_phase = 0.0
	move_and_slide()
	if direction.length() > 0.08:
		working = false
	if character_sprite:
		var desired_texture: Texture2D = PEASANT_HOE if working else PEASANT_IDLE
		if character_sprite.texture.resource_path != desired_texture.resource_path:
			character_sprite.texture = desired_texture
		character_sprite.position.y = -43.0 + (absf(sin(walk_phase)) * 2.0 if direction.length() > 0.08 else 0.0)
		character_sprite.rotation = clampf(direction.x * 0.035, -0.035, 0.035) if direction.length() > 0.08 else 0.0
	queue_redraw()

func _input(event: InputEvent) -> void:
	var viewport_width := get_viewport_rect().size.x
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x >= viewport_width * 0.55:
			working = not working
			queue_redraw()
		elif event.pressed and event.position.x < viewport_width * 0.55 and active_touch == -1:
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
