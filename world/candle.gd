@tool
extends Node2D
## A small candle for decoration and light.

@export var tall := 26.0
var time := 0.0


func _ready() -> void:
	time = position.x


func _process(delta: float) -> void:
	time += delta
	$Glow.position.y = -tall - 10.0
	$Glow.energy = 0.7 + sin(time * 7.0) * 0.05 + sin(time * 17.0) * 0.03
	queue_redraw()


func _draw() -> void:
	var sway := sin(time * 6.0) * 1.5
	draw_circle(Vector2(0, -2), 11.0, Color(0.6, 0.53, 0.5))
	draw_rect(Rect2(-7, -tall, 14, tall), Color(0.76, 0.68, 0.62))
	draw_colored_polygon(PackedVector2Array([Vector2(-5, -tall - 5), Vector2(0, -tall),
		Vector2(5, -tall - 5), Vector2(sway, -tall - 20)]), Color(1.0, 0.7, 0.25))
	draw_circle(Vector2(0, -tall - 5), 3.0, Color(1.0, 0.95, 0.75))
