extends Node2D

const PlayerScript = preload("res://scripts/player.gd")

var player: CharacterBody2D

func _ready() -> void:
	player = CharacterBody2D.new()
	player.set_script(PlayerScript)
	player.position = Vector2(640, 360)
	add_child(player)

func _draw() -> void:
	# Временная сетка с ромбовидной перспективой — заменим полноценными тайлами.
	var tile_w := 96.0
	var tile_h := 48.0
	for y in range(-16, 17):
		for x in range(-20, 21):
			var center := Vector2(640 + (x - y) * tile_w * 0.5, 360 + (x + y) * tile_h * 0.5)
			var points := PackedVector2Array([
				center + Vector2(0, -tile_h * 0.5),
				center + Vector2(tile_w * 0.5, 0),
				center + Vector2(0, tile_h * 0.5),
				center + Vector2(-tile_w * 0.5, 0)
			])
			draw_colored_polygon(points, Color(0.20, 0.23, 0.20, 1))
			draw_polyline(points + PackedVector2Array([points[0]]), Color(0.28, 0.31, 0.27, 1), 1.0)

func _process(_delta: float) -> void:
	queue_redraw()
