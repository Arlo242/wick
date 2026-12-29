extends Node2D
## A patch of hot ground behind a magma slug. It cools down by itself.

var time_left := 1.5
var time := 0.0


func _physics_process(delta: float) -> void:
	time += delta
	time_left -= delta
	if time_left <= 0.0:
		queue_free()
		return
	var player := get_tree().get_first_node_in_group("player")
	if player and time_left > 0.3:
		var gap: Vector2 = player.global_position - global_position
		if absf(gap.x) < 24.0 and absf(gap.y) < 9.0:
			player.hurt_from(global_position.x)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var fade := minf(time_left, 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, 22.0, Color(1.0, 0.35, 0.08, fade))
	draw_circle(Vector2.ZERO, 13.0, Color(1.0, 0.8, 0.3, fade))
	draw_set_transform(Vector2.ZERO)
	for i in 2:
		var rise := fmod(time * 1.6 + i * 0.5, 1.0)
		draw_circle(Vector2(sin(i * 5.0 + time * 4.0) * 9.0, -rise * 20.0), 2.6 * (1.0 - rise), Color(1.0, 0.65, 0.2, fade))
