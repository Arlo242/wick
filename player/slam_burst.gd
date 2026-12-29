extends Node2D
## The burst of fire where a Magma Slam lands. Just for looks.

const SECONDS := 0.45

var reach := 130.0
var time := 0.0


func _ready() -> void:
	z_index = 5


func _process(delta: float) -> void:
	time += delta
	if time > SECONDS:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t := minf(time / SECONDS, 1.0)
	var wide := reach * (1.0 - pow(1.0 - t, 3.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.28))
	draw_circle(Vector2.ZERO, wide, Color(1.0, 0.45, 0.12, 0.45 * (1.0 - t)))
	draw_arc(Vector2.ZERO, wide, 0.0, TAU, 40, Color(1.0, 0.85, 0.4, 1.0 - t), 9.0 * (1.0 - t) + 2.0)
	draw_set_transform(Vector2.ZERO)
	for i in 11:
		var x := (i - 5) / 5.0 * wide
		var tall := (62.0 - absf(i - 5) * 6.0) * sin(minf(t * 1.4, 1.0) * PI)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 11, 2), Vector2(x + signf(x) * 10.0, -tall - 3.0), Vector2(x + 11, 2)]), Color(1.0, 0.42, 0.1, 0.9 * (1.0 - t)))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 5, 2), Vector2(x + signf(x) * 5.0, -tall * 0.6 - 2.0), Vector2(x + 5, 2)]), Color(1.0, 0.86, 0.4, 1.0 - t))
