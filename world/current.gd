@tool
extends Area2D
## A strong current. It carries Wick along, and he can only swim against a
## weak one. Its position is the top-left corner.

@export var size := Vector2(200, 200)
## Which way it goes, and how fast. Wick swims at 270.
@export var push := Vector2(0, -200)

var time := 0.0


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var player := get_tree().get_first_node_in_group("player")
	if player and player.swimming() and not player.frozen and player.dash_left <= 0.0 \
			and Rect2(global_position, size).has_point(player.global_position + Vector2(0, -25)):
		player.move_and_collide(push * delta)


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var way := push.normalized()
	var side := way.orthogonal()
	var long := absf(size.dot(way.abs()))
	var wide := absf(size.dot(side.abs()))
	var middle := size / 2.0
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.6, 0.95, 1.0, 0.05))
	for i in int(size.x * size.y / 9000.0) + 4:
		var go := fmod(time * push.length() / long * 1.2 + i * 0.381, 1.0)
		var spot := middle + way * (go - 0.5) * long + side * (fmod(i * 0.618, 1.0) - 0.5) * (wide - 16.0)
		var fade := sin(go * PI) * 0.5
		draw_line(spot - way * 26.0, spot, Color(0.75, 0.97, 1.0, fade), 2.5)
		draw_polyline(PackedVector2Array([spot - way * 8.0 + side * 6.0, spot, spot - way * 8.0 - side * 6.0]), Color(0.75, 0.97, 1.0, fade), 2.5)
