extends Node2D
## The little burst of sparks under Wick when he jumps in the air.

const SECONDS := 0.4

var time := 0.0


func _process(delta: float) -> void:
	time += delta
	if time > SECONDS:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t := time / SECONDS
	draw_arc(Vector2.ZERO, 10.0 + t * 30.0, 0, TAU, 24, Color(1.0, 0.8, 0.45, 0.8 * (1.0 - t)), 4.0 * (1.0 - t) + 1.0)
	for i in 9:
		var spark := Vector2.from_angle(PI * i / 8.0) * (8.0 + t * 46.0) + Vector2(0, t * t * 26.0)
		draw_circle(spark, 4.5 * (1.0 - t), Color(1.0, 0.55 + 0.05 * (i % 4), 0.25))
