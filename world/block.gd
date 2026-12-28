@tool
extends StaticBody2D
## Solid ground, wall or platform. Its position is the top-left corner.
## Change "size" in the Inspector to make it bigger. Press Ctrl+D to copy one.

@export var size := Vector2(200, 40):
	set(value):
		size = value
		_update_shape()
		queue_redraw()
## Pale melted wax along the top. Turn off for walls and ceilings.
@export var waxy_top := true:
	set(value):
		waxy_top = value
		queue_redraw()

var shape_node: CollisionShape2D


func _ready() -> void:
	shape_node = CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	add_child(shape_node)
	_update_shape()


func _update_shape() -> void:
	if shape_node:
		shape_node.shape.size = size
		shape_node.position = size / 2.0


func _draw() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = int(position.x * 31.0 + position.y * 17.0 + size.x)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.17, 0.18, 0.29))
	# Speckles of rock, more of them on bigger blocks
	for i in int(size.x * size.y / 5200.0):
		var wide := dice.randf_range(14, 46)
		var tall := dice.randf_range(6, 14)
		if wide + 8.0 > size.x or tall + 30.0 > size.y:
			continue
		var corner := Vector2(dice.randf_range(4, size.x - wide - 4), dice.randf_range(22, size.y - tall - 4))
		draw_rect(Rect2(corner, Vector2(wide, tall)), Color(0.21, 0.22, 0.35) if i % 2 else Color(0.14, 0.145, 0.24))
	if not waxy_top:
		return
	var wax := Color(0.55, 0.53, 0.66)
	draw_rect(Rect2(0, 0, size.x, 8), wax)
	var x := 6.0
	while x < size.x - 8.0:
		var drip := dice.randf_range(4, 24)
		draw_rect(Rect2(x - 5, 6, 10, drip), wax)
		draw_circle(Vector2(x, 6 + drip), 5.0, wax)
		x += dice.randf_range(16, 62)
	draw_rect(Rect2(0, 0, size.x, 3), Color(0.78, 0.75, 0.86))
