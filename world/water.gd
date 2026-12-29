@tool
extends Area2D
## Deadly to candles. Touching it costs one flame, until Wick has the Air
## Bubble. Then he can swim in it.
## Its position is the top-left corner of the water.

@export var size := Vector2(200, 80):
	set(value):
		size = value
		_update_shape()

## Black ink instead of water. Just as bad for candles!
@export var ink := false
## Glowing lava instead of water. Wick can only swim in it with Obsidian Armor.
@export var lava := false
## How high Wick can leap out of it. Make it bigger where the walls are high.
@export var leap_height := 200.0
## Easier to see through, for places where Wick swims a lot.
@export var clear := false

## The rising lava turns this off: nobody swims in that.
var calm := true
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
		body_entered.connect(func(body: Node2D) -> void:
			if lava and calm and body.lava_proof > 0:
				body.dive_in(self)
			elif ink or lava:
				body.fell_in_water()
			else:
				body.enter_water(self))
		body_exited.connect(func(body: Node2D) -> void: body.leave_water(self))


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
	if ink:
		_draw_ink(body, line)
		return
	if lava:
		_draw_lava(body, line)
		return
	draw_colored_polygon(body, Color(0.12, 0.42, 0.62, 0.3 if clear else 0.85))
	# Slanted light from above, fading into the deep
	for i in int(size.x / 85.0):
		var x := i * 85.0 + 24.0 + sin(time * 0.6 + i * 2.0) * 9.0
		var down := minf(size.y, 95.0)
		draw_colored_polygon(PackedVector2Array([Vector2(x, 8), Vector2(minf(x + 24.0, size.x), 8), Vector2(maxf(x - 6.0, 0.0), down), Vector2(maxf(x - 24.0, 0.0), down)]), Color(0.45, 0.85, 1.0, 0.09))
	if size.y > 60.0 and not clear:
		draw_rect(Rect2(0, 60, size.x, size.y - 60), Color(0.02, 0.08, 0.2, 0.3))
	# Bubbles and glints
	for i in int(size.x / 46.0):
		var rise := fmod(time * (0.18 + fmod(i * 0.07, 0.15)) + i * 0.37, 1.0)
		var spot := Vector2(fmod(i * 73.0 + 19.0, size.x - 10.0) + 5.0 + sin(time * 2.0 + i) * 3.0, lerpf(size.y, 9.0, rise))
		draw_arc(spot, 2.0 + fmod(i * 1.3, 2.5), 0, TAU, 8, Color(0.7, 0.95, 1.0, 0.5 * sin(rise * PI)), 1.2)
		var glint := Vector2(fmod(i * 61.0 + time * 9.0, maxf(size.x - 26.0, 1.0)), 13.0 + fmod(i * 7.0, 14.0))
		draw_line(glint, glint + Vector2(22, 0), Color(0.6, 0.93, 1.0, 0.3 + 0.2 * sin(time * 2.0 + i)), 2.0)
	draw_polyline(line, Color(0.5, 0.9, 1.0), 3.0)


func _draw_lava(body: PackedVector2Array, line: PackedVector2Array) -> void:
	# A warm glow in the air above it
	for i in 4:
		draw_rect(Rect2(0, -26.0 * (i + 1), size.x, 26.0 * (i + 1)), Color(1.0, 0.4, 0.1, 0.06))
	draw_colored_polygon(body, Color(0.93, 0.33, 0.08))
	if size.y > 34.0:
		draw_rect(Rect2(0, 34, size.x, size.y - 34), Color(0.5, 0.08, 0.06, 0.55))
	# Dark crust floating slowly along, and bubbles that pop
	for i in int(size.x / 74.0):
		var wide := 24.0 + fmod(i * 17.0, 34.0)
		var x := fmod(i * 97.0 + time * (7.0 + i % 3 * 4.0), maxf(size.x - wide, 1.0))
		draw_rect(Rect2(x, 12.0 + fmod(i * 13.0, minf(size.y - 20.0, 60.0)), wide, 6), Color(0.3, 0.07, 0.08, 0.75))
		var pop := fmod(time * 0.55 + i * 0.41, 1.0)
		var at := Vector2(fmod(i * 131.0 + 30.0, size.x), 3.0)
		draw_circle(at, pop * 8.0, Color(1.0, 0.75, 0.25, 1.0 - pop))
		draw_circle(at - Vector2(0, pop * 46.0), 2.6 * (1.0 - pop), Color(1.0, 0.8, 0.35))
	draw_polyline(line, Color(1.0, 0.82, 0.32), 5.0)


func _draw_ink(body: PackedVector2Array, line: PackedVector2Array) -> void:
	draw_colored_polygon(body, Color(0.12, 0.07, 0.24))
	for i in int(size.x / 70.0):
		var x := fmod(i * 97.0 + time * 14.0, maxf(size.x - 60.0, 1.0))
		draw_line(Vector2(x, 14 + fmod(i * 11.0, 26.0)), Vector2(x + 44, 14 + fmod(i * 11.0, 26.0)), Color(0.5, 0.36, 0.85, 0.35), 2.5)
		var pop := fmod(time * 0.5 + i * 0.41, 1.0)
		draw_arc(Vector2(fmod(i * 131.0 + 30.0, size.x), 3.0), pop * 11.0, PI, TAU, 10, Color(0.6, 0.45, 0.95, 1.0 - pop), 2.5)
	draw_polyline(line, Color(0.55, 0.4, 0.95), 3.5)
