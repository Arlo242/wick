@tool
extends Area2D
## Deadly to candles. Touching it costs one flame.
## Its position is the top-left corner of the water.

@export var size := Vector2(200, 80):
	set(value):
		size = value
		_update_shape()

var shape_node: CollisionShape2D
var time := 0.0


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	shape_node = CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	add_child(shape_node)
	_update_shape()
	if not Engine.is_editor_hint():
		body_entered.connect(func(body: Node2D) -> void: body.fell_in_water())


func _update_shape() -> void:
	if shape_node:
		shape_node.shape.size = size - Vector2(0, 14)
		shape_node.position = size / 2.0 + Vector2(0, 7)


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var line := PackedVector2Array()
	var steps := maxi(int(size.x / 12.0), 2)
	for i in steps + 1:
		var x := size.x * i / steps
		line.append(Vector2(x, sin(x * 0.05 + time * 2.2) * 3.0 + sin(x * 0.11 - time * 1.4) * 2.0))
	var body := line.duplicate()
	body.append(size)
	body.append(Vector2(0, size.y))
	draw_colored_polygon(body, Color(0.12, 0.42, 0.62, 0.85))
	draw_polyline(line, Color(0.5, 0.9, 1.0), 3.0)
