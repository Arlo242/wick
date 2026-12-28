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


## True if another block covers this spot, so no edge is needed between them.
func _touches_block(spot: Vector2) -> bool:
	for other in get_parent().get_children():
		if other != self and "waxy_top" in other and Rect2(other.position, other.size).has_point(position + spot):
			return true
	return false


func _draw() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = int(position.x * 31.0 + position.y * 17.0 + size.x)
	var rock := Color(0.17, 0.18, 0.29)
	draw_rect(Rect2(Vector2.ZERO, size), rock)
	# Darker the deeper it goes
	for i in 4:
		var deep := 60.0 + i * 55.0
		if deep < size.y:
			draw_rect(Rect2(0, deep, size.x, size.y - deep), Color(0.05, 0.05, 0.12, 0.14))
	# Layers of rock that wave up and down
	var y := dice.randf_range(34, 54)
	while y < size.y - 12.0:
		var layer := PackedVector2Array()
		var steps := maxi(int(size.x / 26.0), 2)
		for i in steps + 1:
			layer.append(Vector2(size.x * i / steps, clampf(y + dice.randf_range(-4, 4), 0, size.y)))
		draw_polyline(layer, Color(0.11, 0.115, 0.2, 0.8), 2.0)
		y += dice.randf_range(34, 62)
	# Stones set into it, each with a lit top edge and a shadow
	for i in int(size.x * size.y / 3600.0):
		var wide := dice.randf_range(14, 48)
		var tall := dice.randf_range(8, 19)
		if wide + 10.0 > size.x or tall + 32.0 > size.y:
			continue
		var at := Vector2(dice.randf_range(5, size.x - wide - 5), dice.randf_range(24, size.y - tall - 5))
		var cut := minf(5.0, tall * 0.4)
		var stone := PackedVector2Array([at + Vector2(cut, 0), at + Vector2(wide - cut, 0), at + Vector2(wide, cut), at + Vector2(wide, tall - cut),
			at + Vector2(wide - cut, tall), at + Vector2(cut, tall), at + Vector2(0, tall - cut), at + Vector2(0, cut)])
		draw_colored_polygon(stone, rock.lightened(dice.randf_range(0.02, 0.09)) if i % 3 else rock.darkened(0.2))
		draw_line(stone[0], stone[1], rock.lightened(0.2), 1.5)
		draw_line(stone[5], stone[4], rock.darkened(0.45), 2.0)
	# Cracks
	for i in int(size.x * size.y / 26000.0):
		var spot := Vector2(dice.randf_range(12, maxf(size.x - 12.0, 13.0)), dice.randf_range(20, maxf(size.y - 40.0, 21.0)))
		var crack := PackedVector2Array([spot])
		for step in 4:
			spot += Vector2(dice.randf_range(-9, 9), dice.randf_range(5, 12))
			crack.append(spot.clamp(Vector2(2, 2), size - Vector2(2, 2)))
		draw_polyline(crack, Color(0.07, 0.07, 0.14), 2.0)
	# Edges: light on the left, shadow on the right and below
	if not _touches_block(Vector2(-4, size.y - 10.0)):
		draw_rect(Rect2(0, 0, 2.5, size.y), rock.lightened(0.16))
	if not _touches_block(Vector2(size.x + 4.0, size.y - 10.0)):
		draw_rect(Rect2(size.x - 3, 0, 3, size.y), rock.darkened(0.4))
	draw_rect(Rect2(0, size.y - 3, size.x, 3), rock.darkened(0.4))
	if not waxy_top:
		return
	var wax := Color(0.55, 0.53, 0.66)
	draw_rect(Rect2(0, 6, size.x, 7), Color(0.08, 0.08, 0.16, 0.5))
	draw_rect(Rect2(0, 0, size.x, 8), wax)
	var x := 6.0
	while x < size.x - 8.0:
		var drip := dice.randf_range(4, 24)
		var half := dice.randf_range(3.5, 6.0)
		draw_rect(Rect2(x - half + 2, 7, half * 2.0, drip + 3), Color(0.08, 0.08, 0.16, 0.4))
		draw_rect(Rect2(x - half, 6, half * 2.0, drip), wax)
		draw_circle(Vector2(x, 6 + drip), half, wax)
		draw_line(Vector2(x - half * 0.4, 7), Vector2(x - half * 0.4, 5 + drip), Color(0.72, 0.7, 0.82), 1.5)
		draw_circle(Vector2(x + half * 0.3, 6 + drip), half * 0.35, Color(0.42, 0.4, 0.54))
		x += dice.randf_range(16, 52)
	draw_rect(Rect2(0, 0, size.x, 3), Color(0.8, 0.77, 0.88))
