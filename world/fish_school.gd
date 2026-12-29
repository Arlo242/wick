extends Node2D
## A few small fish swimming past, far away in the drowned city.

var color := Color(0.3, 0.45, 0.5)
var swims_to := 2000.0
var speed := 34.0
var time := 0.0
var fish: Array = []   # [spot, size] of each one


func _ready() -> void:
	speed = randf_range(22, 46) * (1.0 if randf() < 0.5 else -1.0)
	scale.x = signf(speed)
	for i in randi_range(6, 11):
		fish.append([Vector2(randf_range(-90, 90), randf_range(-34, 34)), randf_range(0.7, 1.3)])


func _process(delta: float) -> void:
	time += delta
	position.x = wrapf(position.x + speed * delta, -200.0, swims_to + 200.0)
	position.y += sin(time * 0.7) * 6.0 * delta


func _draw() -> void:
	for one in fish:
		var at: Vector2 = one[0]
		var big: float = one[1]
		draw_colored_polygon(PackedVector2Array([at + Vector2(11, 0) * big, at + Vector2(3, -4.5) * big, at + Vector2(-7, -1) * big,
			at + Vector2(-13, -5) * big, at + Vector2(-11, 0) * big, at + Vector2(-13, 5) * big, at + Vector2(-7, 1) * big, at + Vector2(3, 4.5) * big]), color)
		draw_line(at + Vector2(-4, -1.5) * big, at + Vector2(7, -1.5) * big, color.lightened(0.25), 1.3)
