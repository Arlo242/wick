extends Area2D
## A sharp little crystal shot by a crystal spider. Hit it with the match to
## send it back: it knocks spiders off their walls.

var velocity := Vector2.ZERO
var batted := false     # true once Wick has hit it back
var time_left := 3.5
var time := 0.0


func _ready() -> void:
	z_index = 5
	collision_layer = 4
	collision_mask = 0
	var shape_node := CollisionShape2D.new()
	shape_node.shape = CircleShape2D.new()
	shape_node.shape.radius = 18.0
	add_child(shape_node)
	# Shines, even in a dark room
	var self_lit := CanvasItemMaterial.new()
	self_lit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = self_lit


func take_hit(_damage: int, direction: Vector2) -> void:
	# It flies back the way it came, or wherever Wick swings if that is behind it
	var back := -velocity.normalized()
	batted = true
	velocity = (back if back.dot(direction) > 0.2 else direction) * 700.0
	time_left = 1.5
	Sfx.play("clink")


func _physics_process(delta: float) -> void:
	time += delta
	time_left -= delta
	position += velocity * delta
	var spot := PhysicsPointQueryParameters2D.new()
	spot.position = global_position
	spot.collision_mask = 1
	if time_left <= 0.0 or not get_world_2d().direct_space_state.intersect_point(spot).is_empty():
		queue_free()
		return
	if batted:
		for spider in get_tree().get_nodes_in_group("crystal_spiders"):
			if not spider.dead and (spider.global_position + spider.away * 16.0 - global_position).length() < 44.0:
				spider.take_hit(1, velocity.normalized())
				queue_free()
				return
		return
	var player := get_tree().get_first_node_in_group("player")
	if player:
		var gap: Vector2 = (player.global_position + Vector2(0, -25) - global_position).abs()
		if gap.x < 20.0 and gap.y < 31.0:
			player.hurt_from(global_position.x)
			queue_free()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var color := Color(1.0, 0.75, 0.3) if batted else Color(0.4, 0.9, 1.0)
	var way := velocity.normalized()
	var side := way.orthogonal() * (6.0 + sin(time * 20.0) * 0.8)
	draw_line(-way * 12.0, -way * 34.0, Color(color, 0.35), 5.0)
	draw_circle(Vector2.ZERO, 15.0, Color(color, 0.18))
	draw_colored_polygon(PackedVector2Array([way * 17.0, side, -way * 12.0, -side]), color)
	draw_colored_polygon(PackedVector2Array([way * 17.0, side, -way * 12.0]), color.lightened(0.5))
