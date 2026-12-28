extends Node2D
## Water thrown by the boss. A "wave" slides along the ground, so jump it.
## A "drop" flies through the air and falls.

var velocity := Vector2.ZERO
var is_wave := false
var time_left := 2.5
var time := 0.0


func _physics_process(delta: float) -> void:
	time += delta
	time_left -= delta
	if not is_wave:
		velocity.y += 1100.0 * delta
	position += velocity * delta
	var middle := global_position + Vector2(0, -16 if is_wave else 0)
	var ray := PhysicsPointQueryParameters2D.new()
	ray.position = middle
	ray.collision_mask = 1
	if time_left <= 0.0 or not get_world_2d().direct_space_state.intersect_point(ray).is_empty():
		queue_free()
		return
	var player := get_tree().get_first_node_in_group("player")
	if player:
		var gap: Vector2 = (player.global_position + Vector2(0, -25) - middle).abs()
		var reach := Vector2(24, 34) if is_wave else Vector2(20, 32)
		if gap.x < reach.x and gap.y < reach.y:
			player.hurt_from(global_position.x)
	queue_redraw()


func _draw() -> void:
	var blue := Color(0.3, 0.7, 0.92)
	var pale := Color(0.75, 0.97, 1.0)
	if is_wave:
		var way := signf(velocity.x)
		var tall := 34.0 + sin(time * 20.0) * 3.0
		draw_colored_polygon(PackedVector2Array([Vector2(-26 * way, 0), Vector2(-6 * way, -tall * 0.6),
			Vector2(12 * way, -tall), Vector2(20 * way, -tall * 0.6), Vector2(14 * way, 0)]), blue)
		draw_line(Vector2(-6 * way, -tall * 0.6), Vector2(12 * way, -tall), pale, 3.0)
	else:
		draw_circle(Vector2.ZERO, 11.0, blue)
		draw_circle(Vector2(-3, -3), 4.0, pale)
