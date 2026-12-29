extends Node2D
## A small tornado that rolls along the ground. Jump over it, or dash through.

const TALL := 92.0

var speed := 260.0
var time := 0.0
var time_left := 5.0


func _physics_process(delta: float) -> void:
	time += delta
	time_left -= delta
	position.x += speed * delta
	var spot := PhysicsPointQueryParameters2D.new()
	spot.position = global_position + Vector2(signf(speed) * 20.0, -30)
	spot.collision_mask = 1
	if time_left <= 0.0 or not get_world_2d().direct_space_state.intersect_point(spot).is_empty():
		set_physics_process(false)
		var tween := create_tween()
		tween.tween_property(self, "scale", Vector2(0.2, 1.4), 0.25)
		tween.tween_callback(queue_free)
		return
	var player := get_tree().get_first_node_in_group("player")
	if player:
		var gap: Vector2 = player.global_position - global_position
		if absf(gap.x) < 30.0 and gap.y > -TALL + 14.0 and gap.y < 30.0 and player.dash_left <= 0.0:
			player.hurt_from(global_position.x)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	for i in 9:
		var up := i / 8.0
		var wide := lerpf(9.0, 40.0, up)
		var sway := sin(time * 7.0 + up * 4.0) * 7.0
		draw_set_transform(Vector2(sway, -up * TALL), 0.0, Vector2(1.0, 0.3))
		draw_circle(Vector2.ZERO, wide, Color(0.7, 0.95, 0.85, 0.22))
		var turn := time * 13.0 + i
		draw_arc(Vector2.ZERO, wide, turn, turn + 3.6, 16, Color(0.85, 1.0, 0.93, 0.95), 7.0)
	draw_set_transform(Vector2.ZERO)
	for i in 4:
		var a := time * 9.0 + i * 1.6
		draw_circle(Vector2(cos(a) * 34.0, -14.0 - i * 21.0 + sin(a) * 6.0), 3.0, Color(0.55, 0.7, 0.5))
