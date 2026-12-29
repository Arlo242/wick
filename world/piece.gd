@tool
extends Area2D
## A little piece of something, like coral. The smith makes armor out of them.
## Which ones Wick has taken is remembered by the node's name, so give every
## piece in a room its own name.

@export_enum("coral") var kind := "coral"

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
	draw_circle(Vector2(0, -20), 30.0 + sin(time * 2.5) * 2.0, Color(1.0, 0.5, 0.55, 0.14))
	draw_coral(self, Vector2.ZERO, 1.0)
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
