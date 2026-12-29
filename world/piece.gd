@tool
extends Area2D
## A little piece of something, like coral. The smith makes armor out of them.
## Which ones Wick has taken is remembered by the node's name, so give every
## piece in a room its own name.

@export_enum("coral", "obsidian", "magma") var kind := "coral"

var time := 0.0


func _ready() -> void:
	var shape_node := CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	shape_node.shape.size = Vector2(46, 60)
	shape_node.position = Vector2(0, -30)
	add_child(shape_node)
	collision_layer = 8
	collision_mask = 2
	if Engine.is_editor_hint():
		return
	if get_tree().get_first_node_in_group("main").is_finished("took " + name):
		queue_free()
	body_entered.connect(_on_body_entered)


func _on_body_entered(player: Node2D) -> void:
	get_tree().call_group("main", "finish", "took " + name)
	player.add_piece(kind)
	queue_free()


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var glow: Color = {"coral": Color(1.0, 0.5, 0.55, 0.14), "obsidian": Color(0.75, 0.5, 1.0, 0.2), "magma": Color(1.0, 0.55, 0.15, 0.25)}[kind]
	draw_circle(Vector2(0, -20), 30.0 + sin(time * 2.5) * 2.0, glow)
	if kind == "coral":
		draw_coral(self, Vector2.ZERO, 1.0)
	elif kind == "magma":
		draw_magma(self, Vector2.ZERO, 1.0, time)
	else:
		draw_obsidian(self, Vector2.ZERO, 1.0)
	for i in 3:
		var turn := time * 1.1 + i * TAU / 3.0
		draw_circle(Vector2(cos(turn) * 25.0, -20 + sin(turn) * 16.0), 1.8, Color(1.0, 0.85, 0.85, 0.8))


## Other scripts use this too, to draw a small piece of coral.
static func draw_coral(on: CanvasItem, foot: Vector2, big: float) -> void:
	for look in [[8.0, Color(0.35, 0.12, 0.2)], [5.0, Color(1.0, 0.5, 0.54)]]:
		for branch in [[Vector2(0, 0), Vector2(0, -20), Vector2(3, -36)], [Vector2(0, -12), Vector2(-12, -20), Vector2(-13, -31)], [Vector2(0, -17), Vector2(12, -23), Vector2(15, -32)]]:
			var points := PackedVector2Array()
			for point: Vector2 in branch:
				points.append(foot + point * big)
			on.draw_polyline(points, look[1], look[0] * big)
			on.draw_circle(points[2], look[0] * 0.62 * big, look[1])


## And a sharp piece of black volcano glass.
static func draw_obsidian(on: CanvasItem, foot: Vector2, big: float) -> void:
	for shard in [[Vector2(-12, 0), Vector2(-17, -20), Vector2(-4, 0)], [Vector2(-8, 0), Vector2(-7, -28), Vector2(3, -40), Vector2(9, -22), Vector2(8, 0)], [Vector2(5, 0), Vector2(18, -24), Vector2(15, 0)]]:
		var points := PackedVector2Array()
		for point: Vector2 in shard:
			points.append(foot + point * big)
		on.draw_colored_polygon(points, Color(0.16, 0.11, 0.24))
		points.append(points[0])
		on.draw_polyline(points, Color(0.68, 0.52, 0.95), 2.0 * big)
	on.draw_line(foot + Vector2(3, -36) * big, foot + Vector2(1, -6) * big, Color(0.9, 0.82, 1.0), 2.0 * big)


## And a chunk of rock with magma still glowing inside.
static func draw_magma(on: CanvasItem, foot: Vector2, big: float, time: float) -> void:
	var chunk := PackedVector2Array()
	for point: Vector2 in [Vector2(-17, 0), Vector2(-20, -14), Vector2(-9, -29), Vector2(7, -32), Vector2(19, -19), Vector2(17, 0)]:
		chunk.append(foot + point * big)
	on.draw_colored_polygon(chunk, Color(0.27, 0.13, 0.16))
	var hot := Color(1.0, 0.6 + 0.15 * sin(time * 3.0), 0.2)
	for crack in [[Vector2(-18, -9), Vector2(-7, -13), Vector2(-2, -4), Vector2(9, -9), Vector2(17, -5)], [Vector2(-7, -13), Vector2(-1, -22), Vector2(6, -31)], [Vector2(9, -9), Vector2(12, -20)]]:
		var line := PackedVector2Array()
		for point: Vector2 in crack:
			line.append(foot + point * big)
		on.draw_polyline(line, hot, 4.0 * big)
	chunk.append(chunk[0])
	on.draw_polyline(chunk, Color(0.5, 0.22, 0.18), 2.0 * big)
