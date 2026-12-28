extends Area2D
## A bowl of hot coals. Every hit knocks out an ember, and it never runs out,
## so Wick can always get enough for a spell or a heal.

var embers_per_hit := 1
var time := 0.0
var flare_up := 0.0


func take_hit(_damage: int, _direction: Vector2) -> void:
	flare_up = 1.0
	Sfx.play("clink")


func _process(delta: float) -> void:
	time += delta
	flare_up = move_toward(flare_up, 0.0, delta * 2.5)
	$Glow.energy = 0.8 + sin(time * 9.0) * 0.06 + flare_up * 0.6
	queue_redraw()


func _draw() -> void:
	var iron := Color(0.4, 0.4, 0.54)
	for x in [-16.0, 16.0]:
		draw_line(Vector2(x * 1.3, 0), Vector2(x * 0.5, -26), iron, 5.0)
	for i in 5:
		var x := (i - 2) * 10.0
		var tall := 20.0 + sin(time * 8.0 + i * 1.9) * 5.0 + flare_up * 16.0 - absf(x) * 0.4
		draw_colored_polygon(PackedVector2Array([Vector2(x - 8, -40), Vector2(x + 8, -40), Vector2(x + sin(time * 6.0 + i) * 3.0, -42 - tall)]), Color(1.0, 0.5, 0.15))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 4, -40), Vector2(x + 4, -40), Vector2(x, -40 - tall * 0.6)]), Color(1.0, 0.85, 0.4))
	draw_colored_polygon(PackedVector2Array([Vector2(-34, -42), Vector2(34, -42), Vector2(20, -22), Vector2(-20, -22)]), iron)
	draw_line(Vector2(-36, -42), Vector2(36, -42), Color(0.6, 0.6, 0.75), 4.0)
