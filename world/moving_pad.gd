extends AnimatableBody2D
## A metal plate that carries Wick. Cogs and lifts make these by themselves.
## You can jump up through it from below.

var size := Vector2(130, 18)


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var shape_node := CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	shape_node.shape.size = size
	shape_node.position = Vector2(0, size.y / 2.0)
	shape_node.one_way_collision = true
	add_child(shape_node)


## Wick asks this, so water never puts him back on something that has moved on.
func is_safe() -> bool:
	return false


func _draw() -> void:
	var left := -size.x / 2.0
	draw_rect(Rect2(left, 0, size.x, size.y), Color(0.5, 0.4, 0.34))
	draw_rect(Rect2(left, 0, size.x, 5), Color(0.98, 0.76, 0.42))
	draw_rect(Rect2(left, size.y - 4, size.x, 4), Color(0.28, 0.22, 0.24))
	var x := left + 10.0
	while x < -left:
		draw_circle(Vector2(x, size.y * 0.58), 2.5, Color(0.86, 0.7, 0.5))
		x += 22.0
