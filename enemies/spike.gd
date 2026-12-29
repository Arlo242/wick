extends Node2D
## A spike from a puffer, or a bubble spat by the big anglerfish. Hurts once.

var velocity := Vector2.ZERO
var bubble := false
var time_left := 0.95
var time := 0.0


func _ready() -> void:
	z_index = 5


func _physics_process(delta: float) -> void:
	time += delta
	time_left -= delta
	position += velocity * delta
	velocity *= exp(-(0.35 if bubble else 1.1) * delta)
	var spot := PhysicsPointQueryParameters2D.new()
	spot.position = global_position
	spot.collision_mask = 1
	if time_left <= 0.0 or not get_world_2d().direct_space_state.intersect_point(spot).is_empty():
		queue_free()
		return
	var player := get_tree().get_first_node_in_group("player")
	if player:
		var gap: Vector2 = (player.global_position + Vector2(0, -25) - global_position).abs()
		var big := 13.0 if bubble else 5.0
		if gap.x < 11.0 + big and gap.y < 23.0 + big:
			player.hurt_from(global_position.x)
			queue_free()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	modulate.a = minf(time_left * 4.0, 1.0)
	if bubble:
		draw_circle(Vector2.ZERO, 15.0, Color(0.55, 0.3, 0.9, 0.45))
		draw_arc(Vector2.ZERO, 15.0 + sin(time * 9.0), 0.0, TAU, 20, Color(0.85, 0.65, 1.0), 2.5)
		draw_arc(Vector2.ZERO, 9.0, 3.5, 4.6, 8, Color.WHITE, 2.5)
		return
	var along := velocity.normalized()
	var side := along.orthogonal() * 4.0
	draw_colored_polygon(PackedVector2Array([along * 13.0, side - along * 7.0, -side - along * 7.0]), Color(1.0, 0.62, 0.3))
