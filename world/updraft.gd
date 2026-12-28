@tool
extends Area2D
## Warm wind that carries Wick upwards. Its position is the top-left corner.
## Wick floats at the top of it and can jump or steer off to the side.

@export var size := Vector2(150, 500):
	set(value):
		size = value
		queue_redraw()
## How fast it carries Wick up.
@export var lift := 520.0

var time := 0.0


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	var shape_node := CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	shape_node.shape.size = size
	shape_node.position = size / 2.0
	add_child(shape_node)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	for body in get_overlapping_bodies():
		if body.frozen or body.dead or body.dash_left > 0.0:
			continue
		if body.velocity.y > -lift:
			body.velocity.y = move_toward(body.velocity.y, -lift, (body.gravity + 2600.0) * delta)


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.65, 0.35, 0.15))
	# Wavy wisps rising, fading in at the bottom and out at the top
	var count := int(size.x * size.y / 6500.0)
	for i in count:
		var x := fmod(i * 61.8, size.x - 24.0) + 12.0
		var rise := fmod(time * (0.35 + fmod(i * 0.13, 0.25)) + i * 0.377, 1.0)
		var y := size.y * (1.0 - rise)
		var wisp := PackedVector2Array()
		for step in 6:
			var down := y + step * 9.0
			if down < size.y:
				wisp.append(Vector2(x + sin(down * 0.05 + time * 3.0 + i) * 6.0, down))
		if wisp.size() > 1:
			draw_polyline(wisp, Color(1.0, 0.82, 0.55, sin(rise * PI) * 0.95), 4.0)
