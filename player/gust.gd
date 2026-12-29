extends Node2D
## The picture of a gust from the Wind Staff. player.gd does the pushing.

const SECONDS := 0.4

var reach := 380.0
var time := 0.0


func _process(delta: float) -> void:
	time += delta
	if time > SECONDS:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t := time / SECONDS
	for i in 9:
		var y := (i - 4) * 14.0
		var from := reach * clampf(t * 1.3 - 0.3 + sin(i * 3.0) * 0.08, 0.0, 1.0)
		var to := reach * clampf(t * 1.5 + sin(i * 3.0) * 0.08, 0.0, 1.0)
		if to > from + 4.0:
			draw_line(Vector2(from, y), Vector2(to, y + sin(time * 20.0 + i) * 5.0), Color(0.8, 1.0, 0.9, 0.85 * (1.0 - t)), 4.0)
	draw_arc(Vector2(reach * t, 0), 44.0, -1.3, 1.3, 14, Color(0.9, 1.0, 0.95, 0.9 * (1.0 - t)), 6.0)
