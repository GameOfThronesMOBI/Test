extends Node2D

const PlayerScript = preload("res://scripts/player.gd")

const TILE_W := 96.0
const TILE_H := 48.0
const MAP_RADIUS := 22

var player: CharacterBody2D
var camera: Camera2D

func _ready() -> void:
	_build_player()
	_build_camera()
	_build_world_collisions()
	_build_visual_assets()
	queue_redraw()

func _build_player() -> void:
	player = CharacterBody2D.new()
	player.name = "Player"
	player.set_script(PlayerScript)
	player.position = Vector2.ZERO
	add_child(player)

func _build_camera() -> void:
	camera = Camera2D.new()
	camera.name = "Camera"
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	camera.zoom = Vector2(1.0, 1.0)
	player.add_child(camera)
	camera.make_current()

func _iso(x: float, y: float) -> Vector2:
	return Vector2((x - y) * TILE_W * 0.5, (x + y) * TILE_H * 0.5)

func _draw() -> void:
	# Широкая игровая местность с ромбовидной изометрической сеткой.
	for y in range(-MAP_RADIUS, MAP_RADIUS + 1):
		for x in range(-MAP_RADIUS, MAP_RADIUS + 1):
			var center := _iso(float(x), float(y))
			var points := PackedVector2Array([
				center + Vector2(0, -TILE_H * 0.5),
				center + Vector2(TILE_W * 0.5, 0),
				center + Vector2(0, TILE_H * 0.5),
				center + Vector2(-TILE_W * 0.5, 0)
			])
			var field := (x > 5 and x < 13 and y > -7 and y < 1)
			var inside := (x > -5 and x < 5 and y > -5 and y < 5)
			var ground := Color(0.20, 0.25, 0.18) if field else (Color(0.30, 0.29, 0.22) if inside else Color(0.19, 0.23, 0.18))
			draw_colored_polygon(points, ground)
			draw_polyline(PackedVector2Array([points[0], points[1], points[2], points[3], points[0]]), Color(0.10, 0.14, 0.11, 0.32), 1.0)
			if field and ((x + y) % 3 == 0):
				draw_line(center + Vector2(-12, 0), center + Vector2(12, 0), Color(0.39, 0.34, 0.21, 0.55), 2.0)
	# Дорога к воротам.
	for i in range(-4, 5):
		var p := _iso(float(i), 6.0)
		draw_colored_polygon(PackedVector2Array([p + Vector2(0,-TILE_H/2), p + Vector2(TILE_W/2,0), p + Vector2(0,TILE_H/2), p + Vector2(-TILE_W/2,0)]), Color(0.34,0.30,0.23))
	# Частокол — четыре стороны, оставлен широкий проём ворот на юге.
	_draw_fence_line(_iso(-6,-6), _iso(6,-6), 0)
	_draw_fence_line(_iso(-6,-6), _iso(-6,6), 1)
	_draw_fence_line(_iso(6,-6), _iso(6,6), 1)
	_draw_fence_line(_iso(-6,6), _iso(-2,6), 0)
	_draw_fence_line(_iso(2,6), _iso(6,6), 0)
	_draw_gate(_iso(0,6))



func _build_visual_assets() -> void:
	# Здания и деревья — отдельные текстурированные спрайты, а не геометрические заглушки.
	_add_art_sprite("res://assets/sprites/medieval_cottage.svg", _iso(-3.0, -2.0) + Vector2(0, -34), Vector2(0.78, 0.78), 4)
	_add_art_sprite("res://assets/sprites/medieval_cottage.svg", _iso(2.0, -3.0) + Vector2(0, -38), Vector2(0.84, 0.84), 5)
	_add_art_sprite("res://assets/sprites/medieval_cottage.svg", _iso(-2.0, 2.0) + Vector2(0, -27), Vector2(0.62, 0.62), 7)
	_add_art_sprite("res://assets/sprites/medieval_cottage.svg", _iso(3.0, 2.0) + Vector2(0, -25), Vector2(0.58, 0.58), 8)
	_add_art_sprite("res://assets/sprites/watchtower.svg", _iso(-6.0, -6.0) + Vector2(0, -42), Vector2(0.55, 0.55), 3)
	_add_art_sprite("res://assets/sprites/watchtower.svg", _iso(6.0, -6.0) + Vector2(0, -42), Vector2(0.55, 0.55), 3)
	_add_art_sprite("res://assets/sprites/watchtower.svg", _iso(-6.0, 6.0) + Vector2(0, -42), Vector2(0.55, 0.55), 15)
	_add_art_sprite("res://assets/sprites/watchtower.svg", _iso(6.0, 6.0) + Vector2(0, -42), Vector2(0.55, 0.55), 15)
	for tree_pos in [Vector2(-1050,-500), Vector2(-900,520), Vector2(1120,-300), Vector2(950,620), Vector2(-1250,150)]:
		_add_art_sprite("res://assets/sprites/oak_tree.svg", tree_pos, Vector2(0.72, 0.72), 2)

func _add_art_sprite(path: String, world_pos: Vector2, sprite_scale: Vector2, order: int) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load(path)
	sprite.position = world_pos
	sprite.scale = sprite_scale
	sprite.z_index = order
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(sprite)

func _draw_fence_line(a: Vector2, b: Vector2, _axis: int) -> void:
	draw_line(a + Vector2(0, -12), b + Vector2(0, -12), Color(0.18,0.12,0.08), 15.0)
	draw_line(a + Vector2(0, -18), b + Vector2(0, -18), Color(0.43,0.29,0.17), 9.0)
	var length := a.distance_to(b)
	var count := int(length / 28.0)
	for i in range(count + 1):
		var p := a.lerp(b, float(i) / maxf(1.0, float(count)))
		draw_line(p + Vector2(0,-8), p + Vector2(0,-31), Color(0.53,0.37,0.22), 5.0)
		draw_line(p + Vector2(-2,-30), p + Vector2(0,-37), Color(0.65,0.47,0.29), 2.0)

func _draw_gate(center: Vector2) -> void:
	draw_rect(Rect2(center + Vector2(-54,-54), Vector2(108,13)), Color(0.19,0.13,0.08))
	for i in range(7):
		draw_line(center + Vector2(-48 + i*16,-53), center + Vector2(-48 + i*16,-24), Color(0.56,0.38,0.22), 5.0)
	draw_line(center + Vector2(-55,-55), center + Vector2(55,-55), Color(0.69,0.49,0.29), 5.0)

func _draw_house(center: Vector2, size: Vector2, wall_color: Color) -> void:
	var base := center + Vector2(0,-8)
	draw_colored_polygon(PackedVector2Array([base+Vector2(-size.x/2,0),base+Vector2(0,size.y/2),base+Vector2(size.x/2,0),base+Vector2(0,-size.y/2)]), Color(0.12,0.10,0.08))
	draw_rect(Rect2(center + Vector2(-size.x*0.34,-size.y*0.70), Vector2(size.x*0.68,size.y*0.62)), wall_color)
	draw_colored_polygon(PackedVector2Array([center+Vector2(-size.x*0.42,-size.y*0.68),center+Vector2(0,-size.y*1.18),center+Vector2(size.x*0.42,-size.y*0.68)]), Color(0.20,0.15,0.12))
	draw_rect(Rect2(center+Vector2(-7,-size.y*0.35),Vector2(14,30)),Color(0.12,0.09,0.07))
	draw_rect(Rect2(center+Vector2(17,-size.y*0.48),Vector2(12,10)),Color(0.67,0.52,0.30))

func _draw_tower(center: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([center+Vector2(-34,0),center+Vector2(0,18),center+Vector2(34,0),center+Vector2(0,-18)]),Color(0.12,0.09,0.06))
	draw_rect(Rect2(center+Vector2(-24,-65),Vector2(48,65)),Color(0.35,0.24,0.15))
	draw_rect(Rect2(center+Vector2(-30,-72),Vector2(60,13)),Color(0.20,0.14,0.09))
	for x in [-20,-5,10,25]:
		draw_rect(Rect2(center+Vector2(x,-84),Vector2(7,18)),Color(0.48,0.33,0.20))

func _draw_tree(p: Vector2) -> void:
	draw_ellipse(p+Vector2(0,10),Vector2(22,10),Color(0.07,0.08,0.06,0.55))
	draw_rect(Rect2(p+Vector2(-5,-18),Vector2(10,30)),Color(0.25,0.17,0.11))
	draw_circle(p+Vector2(0,-35),25,Color(0.12,0.20,0.13))
	draw_circle(p+Vector2(-13,-42),17,Color(0.16,0.25,0.15))
	draw_circle(p+Vector2(14,-47),16,Color(0.20,0.27,0.16))

func draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(25):
		var angle := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle)*radius.x,sin(angle)*radius.y))
	draw_colored_polygon(points,color)

func _build_world_collisions() -> void:
	# Физические ограничители пока задают границы стартовой зоны.
	_add_wall(Vector2(-760,-500),Vector2(30,30))
	_add_wall(Vector2(760,-500),Vector2(30,30))
	_add_wall(Vector2(-760,500),Vector2(30,30))
	_add_wall(Vector2(760,500),Vector2(30,30))

func _add_wall(pos: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = pos
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
