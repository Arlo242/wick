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
	# Some places were built by hand, so they are not made of rock and wax
	match get_parent().get("theme"):
		"library":
			_draw_woodwork(dice)
			return
		"drowned":
			_draw_masonry(dice)
			return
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


## A box that changes color from top to bottom.
func _faded(box: Rect2, top: Color, bottom: Color) -> void:
	draw_polygon(PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]),
		PackedColorArray([top, top, bottom, bottom]))


## For the library: floorboards on top, and carved panels of dark wood below.
func _draw_woodwork(dice: RandomNumberGenerator) -> void:
	var wood := Color(0.27, 0.165, 0.125)
	var light := wood.lightened(0.2)
	var dark := wood.darkened(0.5)
	draw_rect(Rect2(Vector2.ZERO, size), wood.darkened(0.25))
	var top := 26.0 if waxy_top else 10.0
	if size.y > 60.0:
		# Rows of panels, each one set into its frame
		var rows := maxi(int((size.y - top) / 120.0), 1)
		var columns := maxi(int(size.x / 105.0), 1)
		var wide := size.x / columns
		var tall := (size.y - top - 6.0) / rows
		for row in rows:
			for column in columns:
				var box := Rect2(column * wide + 9.0, top + row * tall + 8.0, wide - 18.0, tall - 16.0)
				if box.size.x < 12.0 or box.size.y < 12.0:
					continue
				var shade := wood.lerp(dark, dice.randf_range(0.1, 0.4))
				_faded(box, shade.darkened(0.25), shade)
				# Grain in the wood
				for i in 4:
					var x := box.position.x + box.size.x * (i + dice.randf_range(0.2, 0.8)) / 4.0
					draw_line(Vector2(x, box.position.y + 3), Vector2(x + dice.randf_range(-4, 4), box.end.y - 3), Color(dark, 0.45), 1.5)
				draw_line(box.position, Vector2(box.end.x, box.position.y), dark, 3.0)
				draw_line(box.position, Vector2(box.position.x, box.end.y), dark, 3.0)
				draw_line(Vector2(box.position.x, box.end.y), box.end, light, 2.0)
				draw_line(Vector2(box.end.x, box.position.y), box.end, light, 1.5)
				if box.size.x > 50.0 and box.size.y > 60.0:
					var inside := box.grow(-11.0)
					draw_rect(inside, Color(wood.lightened(0.05), 0.55))
					draw_line(inside.position, Vector2(inside.end.x, inside.position.y), light, 1.5)
					draw_line(Vector2(inside.position.x, inside.end.y), inside.end, dark, 2.0)
		# Darker the deeper it goes
		_faded(Rect2(0, top, size.x, size.y - top), Color(0.03, 0.02, 0.05, 0.0), Color(0.03, 0.02, 0.05, 0.55))
	else:
		_faded(Rect2(0, 8, size.x, size.y - 8), wood, dark)
	if not _touches_block(Vector2(-4, size.y - 10.0)):
		draw_rect(Rect2(0, 0, 3, size.y), light)
	if not _touches_block(Vector2(size.x + 4.0, size.y - 10.0)):
		draw_rect(Rect2(size.x - 4, 0, 4, size.y), dark)
	draw_rect(Rect2(0, size.y - 4, size.x, 4), dark)
	if not waxy_top:
		return
	# Worn floorboards, and a strip of carved wood under them
	var board := Color(0.56, 0.37, 0.24)
	_faded(Rect2(0, 0, size.x, 12), board.lightened(0.12), board.darkened(0.2))
	var x := 0.0
	while x < size.x:
		var long := dice.randf_range(56, 120)
		draw_rect(Rect2(x, 1, minf(long, size.x - x), 11), Color(dark if dice.randf() < 0.5 else light, dice.randf_range(0.0, 0.3)))
		draw_line(Vector2(x, 0), Vector2(x, 12), dark, 2.0)
		draw_circle(Vector2(minf(x + 5.0, size.x - 2.0), 6), 1.3, dark)
		x += long
	draw_line(Vector2(0, 1), Vector2(size.x, 1), Color(0.86, 0.66, 0.46), 2.0)
	draw_rect(Rect2(0, 12, size.x, 4), dark)
	if size.y > 26.0:
		_faded(Rect2(0, 16, size.x, 8), light, wood)
		for i in int(size.x / 16.0):
			draw_rect(Rect2(i * 16.0 + 5.0, 17, 6, 6), dark)
	if size.y <= 60.0 and size.x > 90.0:
		# Shelves on the wall rest on carved brackets
		for side in [0.0, 1.0]:
			var foot := Vector2(lerpf(16.0, size.x - 16.0, side), size.y)
			var way := 1.0 if side == 0.0 else -1.0
			draw_colored_polygon(PackedVector2Array([foot + Vector2(-way * 7, 0), foot + Vector2(way * 26, 0), foot + Vector2(way * 13, 9), foot + Vector2(way * 5, 24), foot + Vector2(-way * 7, 34)]), wood)
			draw_polyline(PackedVector2Array([foot + Vector2(way * 26, 0), foot + Vector2(way * 13, 9), foot + Vector2(way * 5, 24), foot + Vector2(-way * 7, 34)]), light, 2.0)


## For the drowned city: big cut stones, worn by the sea, with weed on top.
func _draw_masonry(dice: RandomNumberGenerator) -> void:
	var stone := Color(0.25, 0.31, 0.37)
	var gap := Color(0.07, 0.1, 0.15)
	var weed := Color(0.2, 0.42, 0.3)
	draw_rect(Rect2(Vector2.ZERO, size), gap)
	var top := 18.0 if waxy_top else 0.0
	var y := top
	var row := 0
	while y < size.y:
		var tall := minf(36.0, size.y - y)
		var x := -dice.randf_range(0, 40) if row % 2 else 0.0
		while x < size.x:
			var wide := dice.randf_range(52, 96)
			var from := maxf(x, 0.0)
			var to := minf(x + wide, size.x)
			if to - from > 5.0 and tall > 5.0:
				var box := Rect2(from + 1.5, y + 1.5, to - from - 3.0, tall - 3.0)
				var shade := stone.lightened(dice.randf_range(0.0, 0.1)) if dice.randf() < 0.6 else stone.darkened(dice.randf_range(0.0, 0.22))
				if dice.randf() < 0.16:
					shade = shade.lerp(weed, 0.3)
				_faded(box, shade.lightened(0.05), shade.darkened(0.22))
				draw_line(box.position, Vector2(box.end.x, box.position.y), Color(shade.lightened(0.3), 0.75), 1.5)
				draw_line(Vector2(box.position.x, box.position.y), Vector2(box.position.x, box.end.y), Color(shade.lightened(0.2), 0.5), 1.5)
				# Pits and chips
				for i in dice.randi_range(0, 3):
					var pit := Vector2(dice.randf_range(box.position.x + 3, box.end.x - 3), dice.randf_range(box.position.y + 4, box.end.y - 3))
					draw_circle(pit, dice.randf_range(1.0, 2.6), Color(gap, 0.6))
				if dice.randf() < 0.12 and box.size.x > 30.0:
					draw_colored_polygon(PackedVector2Array([box.end, box.end - Vector2(dice.randf_range(9, 18), 0), box.end - Vector2(0, dice.randf_range(8, 16))]), gap)
			x += wide
		y += 36.0
		row += 1
	# Barnacles in little groups
	for i in int(size.x * size.y / 30000.0):
		var at := Vector2(dice.randf_range(12, maxf(size.x - 12.0, 13.0)), dice.randf_range(24, maxf(size.y - 8.0, 25.0)))
		for k in 5:
			var spot := (at + Vector2(dice.randf_range(-11, 11), dice.randf_range(-8, 8))).clamp(Vector2(4, 4), size - Vector2(4, 4))
			var big := dice.randf_range(2.2, 4.2)
			draw_circle(spot, big, Color(0.56, 0.62, 0.6))
			draw_circle(spot, big * 0.45, Color(0.16, 0.2, 0.24))
	if size.y > 90.0:
		_faded(Rect2(0, 40, size.x, size.y - 40), Color(0.02, 0.05, 0.1, 0.0), Color(0.02, 0.05, 0.1, 0.5))
	if not _touches_block(Vector2(-4, size.y - 10.0)):
		draw_rect(Rect2(0, 0, 3, size.y), stone.lightened(0.22))
	if not _touches_block(Vector2(size.x + 4.0, size.y - 10.0)):
		draw_rect(Rect2(size.x - 4, 0, 4, size.y), gap)
	draw_rect(Rect2(0, size.y - 3, size.x, 3), gap)
	if not waxy_top:
		return
	# Paving slabs, with weed hanging over the edge
	var slab := Color(0.47, 0.56, 0.6)
	_faded(Rect2(0, 0, size.x, 14), slab, slab.darkened(0.35))
	var x := dice.randf_range(40, 90)
	while x < size.x:
		draw_line(Vector2(x, 0), Vector2(x + dice.randf_range(-3, 3), 14), gap, 2.0)
		x += dice.randf_range(60, 120)
	draw_line(Vector2(0, 1), Vector2(size.x, 1), slab.lightened(0.35), 2.0)
	draw_rect(Rect2(0, 14, size.x, 4), Color(gap, 0.9))
	x = dice.randf_range(4, 40)
	while x < size.x - 14.0:
		var wide := minf(dice.randf_range(16, 70), size.x - x)
		var moss := PackedVector2Array([Vector2(x, 0)])
		var steps := maxi(int(wide / 7.0), 2)
		moss.append(Vector2(x + wide, 0))
		for i in steps + 1:
			moss.append(Vector2(x + wide * (1.0 - float(i) / steps), dice.randf_range(4, 9) + (dice.randf_range(4, 18) if i % 2 else 0.0)))
		draw_colored_polygon(moss, weed.darkened(dice.randf_range(0.0, 0.3)))
		draw_line(Vector2(x, 1), Vector2(x + wide, 1), weed.lightened(0.3), 2.5)
		x += wide + dice.randf_range(24, 130)
