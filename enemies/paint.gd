extends RefCounted
## Brushes that every enemy shares. They color a shape as if light falls on it
## from above, so it looks round instead of flat.

const LIGHT := Vector3(-0.25, -0.8, 0.545)
const RINGS := [0.35, 0.62, 0.82, 0.94, 1.0]

static var _ball_points := PackedVector2Array()
static var _links := {}       # which corners belong together, for each shape
static var _ball_colors := {} # remembered, because mixing colors is slow
static var _stones := {}
static var _stone_colors := {}


## The color of a round thing at one spot. The spot goes from -1 to 1.
static func shade(color: Color, spot: Vector2) -> Color:
	var up := sqrt(maxf(1.0 - spot.length_squared(), 0.0))
	return tone(color, LIGHT.x * spot.x + LIGHT.y * spot.y + LIGHT.z * up)


static func tone(color: Color, light: float) -> Color:
	if light > 0.55:
		return color.lightened((light - 0.55) * 0.8)
	return color.darkened(minf((0.55 - light) * 0.62, 0.66))


static func _link(count: int, rings: int) -> PackedInt32Array:
	var key := Vector2i(count, rings)
	if not _links.has(key):
		var link := PackedInt32Array()
		for i in count:
			var next := (i + 1) % count
			link.append_array([0, 1 + i, 1 + next])
			for ring in rings - 1:
				var a := 1 + ring * count
				var b := a + count
				link.append_array([a + i, b + i, b + next, a + i, b + next, a + next])
		_links[key] = link
	return _links[key]


## A round or egg-shaped thing.
static func ball(on: CanvasItem, at: Vector2, size: Vector2, color: Color, turn := 0.0) -> void:
	if _ball_points.is_empty():
		_ball_points.append(Vector2.ZERO)
		for ring: float in RINGS:
			for i in 24:
				_ball_points.append(Vector2.from_angle(TAU * i / 24.0) * ring)
	var key := Vector2i(color.to_rgba32(), roundi(turn * 8.0))
	if not _ball_colors.has(key):
		if _ball_colors.size() > 600:
			_ball_colors.clear()
		var colors := PackedColorArray()
		for point in _ball_points:
			colors.append(shade(color, point.rotated(turn)))
		_ball_colors[key] = colors
	RenderingServer.canvas_item_add_triangle_array(on.get_canvas_item(), _link(24, RINGS.size()),
		Transform2D(turn, size, 0.0, at) * _ball_points, _ball_colors[key])


## Any shape without deep dents, rounded like a pillow.
static func solid(on: CanvasItem, outline: PackedVector2Array, middle: Vector2, color: Color) -> void:
	fill(on, outline, middle, func(spot: Vector2) -> Color: return shade(color, spot))


## Any shape, where "paint" picks the color of each spot. (0, 0) is the middle,
## and a spot with length 1 is on the edge.
static func fill(on: CanvasItem, outline: PackedVector2Array, middle: Vector2, paint: Callable, rings: Array = RINGS) -> void:
	var points := PackedVector2Array([middle])
	var colors := PackedColorArray([paint.call(Vector2.ZERO)])
	for ring: float in rings:
		points.append_array(Transform2D(0.0, Vector2(ring, ring), 0.0, middle - middle * ring) * outline)
		for corner in outline:
			colors.append(paint.call((corner - middle).normalized() * ring))
	RenderingServer.canvas_item_add_triangle_array(on.get_canvas_item(), _link(outline.size(), rings.size()), points, colors)


## A long round thing: a leg, a tail, a neck. Each point has its own width.
static func tube(on: CanvasItem, path: PackedVector2Array, widths: Array, color: Color) -> void:
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var link := PackedInt32Array()
	var last := path.size() - 1
	for i in path.size():
		var along := (path[mini(i + 1, last)] - path[maxi(i - 1, 0)]).normalized()
		var side := along.orthogonal()
		for k in 5:
			var over: float = [-1.0, -0.6, 0.0, 0.6, 1.0][k]
			points.append(path[i] + side * over * float(widths[i]))
			colors.append(shade(color, side * over))
			if i < last and k < 4:
				var a := i * 5 + k
				link.append_array([a, a + 1, a + 6, a, a + 6, a + 5])
	RenderingServer.canvas_item_add_triangle_array(on.get_canvas_item(), link, points, colors)


## A curved line of points from one place to another, for tube().
static func bend(from: Vector2, over: Vector2, to: Vector2, steps := 8) -> PackedVector2Array:
	var path := PackedVector2Array()
	for i in steps + 1:
		var t := float(i) / steps
		path.append(from.lerp(over, t).lerp(over.lerp(to, t), t))
	return path


## Widths for tube() that go evenly from one size to another.
static func taper(from: float, to: float, steps := 8) -> Array:
	var widths := []
	for i in steps + 1:
		widths.append(lerpf(from, to, float(i) / steps))
	return widths


## A tooth, a horn or a claw.
static func spike(on: CanvasItem, root: Vector2, tip: Vector2, wide: float, color: Color, curve := 0.0) -> void:
	var over := root.lerp(tip, 0.5) + (tip - root).orthogonal() * curve
	tube(on, bend(root, over, tip, 4), [wide, wide * 0.82, wide * 0.58, wide * 0.3, 0.2], color)


## Short hairs standing out from a round thing.
static func fur(on: CanvasItem, at: Vector2, size: Vector2, long: float, color: Color, hairs := 26, sway := 0.0) -> void:
	var lines := PackedVector2Array()
	for i in hairs:
		var way := Vector2.from_angle(TAU * i / hairs)
		var root := at + way * size * 0.8
		lines.append(root)
		lines.append(at + way * size + way.rotated(0.35 * sin(i * 2.7) + sway) * long * (0.7 + 0.3 * sin(i * 5.1)))
	on.draw_multiline(lines, color, 1.4)


## A wet, shiny eye.
static func eye(on: CanvasItem, at: Vector2, size: float, look: Vector2, iris: Color, white := Color(0.93, 0.92, 0.86)) -> void:
	on.draw_circle(at, size + 1.4, Color(0.05, 0.03, 0.06, 0.75))
	ball(on, at, Vector2(size, size), white)
	var middle := at + look * size * 0.3
	on.draw_circle(middle, size * 0.62, iris.darkened(0.5))
	on.draw_circle(middle, size * 0.52, iris)
	on.draw_circle(middle, size * 0.28, Color(0.03, 0.02, 0.04))
	on.draw_circle(at + Vector2(-size * 0.25, -size * 0.35), size * 0.2, Color(1, 1, 1, 0.95))


## A rough boulder with flat, chipped faces.
static func stone(on: CanvasItem, at: Vector2, size: Vector2, turn: float, looks: int, color: Color) -> void:
	if not _stones.has(looks):
		_stones[looks] = _cut_stone(looks)
	var key := Vector2i(color.to_rgba32(), looks)
	if not _stone_colors.has(key):
		if _stone_colors.size() > 500:
			_stone_colors.clear()
		var colors := PackedColorArray()
		for light: float in _stones[looks][1]:
			colors.append(tone(color, light))
		_stone_colors[key] = colors
	var points: PackedVector2Array = _stones[looks][0]
	RenderingServer.canvas_item_add_triangle_array(on.get_canvas_item(), _stones[looks][2],
		Transform2D(turn, at) * (Transform2D(0.0, size * 0.5, 0.0, Vector2.ZERO) * points), _stone_colors[key])


static func _cut_stone(looks: int) -> Array:
	var dice := RandomNumberGenerator.new()
	dice.seed = looks * 977
	var rings := []
	for ring: float in [1.0, 0.84, 0.56, 0.26]:
		var spots := []
		for i in 12:
			var a := i * TAU / 12.0 + 0.3 + (0.0 if ring == 1.0 else dice.randf_range(-0.16, 0.16))
			# Between a circle and a box, with uneven corners
			var corner := Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.68), signf(sin(a)) * pow(absf(sin(a)), 0.68))
			spots.append(corner * ring * dice.randf_range(0.92, 1.07))
		rings.append(spots)
	var points := []
	var lights := []
	var add := func(corners: Array) -> void:
		var middle: Vector2 = (corners[0] + corners[1] + corners[2]) / 3.0
		var face := _light_at(middle) + dice.randf_range(-0.16, 0.16)
		for corner: Vector2 in corners:
			points.append(corner)
			lights.append(lerpf(_light_at(corner), face, 0.62))
	for i in 12:
		var next := (i + 1) % 12
		for ring in 3:
			var out: Array = rings[ring]
			var inside: Array = rings[ring + 1]
			add.call([out[i], out[next], inside[i]])
			add.call([out[next], inside[next], inside[i]])
		add.call([rings[3][i], rings[3][next], Vector2.ZERO])
	return [PackedVector2Array(points), lights, PackedInt32Array(range(points.size()))]


static func _light_at(spot: Vector2) -> float:
	spot = spot.limit_length(1.0)
	return LIGHT.x * spot.x + LIGHT.y * spot.y + LIGHT.z * sqrt(1.0 - spot.length_squared())
