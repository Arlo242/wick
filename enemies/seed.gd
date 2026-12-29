extends Area2D
## A thorny seed spat by a thorn flower. Hit it with the match to bat it back.

const Paint := preload("res://enemies/paint.gd")

var velocity := Vector2.ZERO
var batted := false     # true once Wick has hit it back
var time_left := 4.0
var time := 0.0


func _ready() -> void:
	z_index = 5
	collision_layer = 4
	collision_mask = 0
	var shape_node := CollisionShape2D.new()
	shape_node.shape = CircleShape2D.new()
	shape_node.shape.radius = 18.0
	add_child(shape_node)


func take_hit(_damage: int, direction: Vector2) -> void:
	batted = true
	velocity = direction * 720.0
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
		for flower in get_tree().get_nodes_in_group("thorn_flowers"):
			if not flower.dead and (flower.global_position + Vector2(0, -44) - global_position).length() < 46.0:
				flower.take_hit(2, velocity.normalized())
				queue_free()
				return
		return
	var player := get_tree().get_first_node_in_group("player")
	if player:
		var gap: Vector2 = (player.global_position + Vector2(0, -25) - global_position).abs()
		if gap.x < 23.0 and gap.y < 34.0:
			player.hurt_from(global_position.x)
			queue_free()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	# A hard burr, covered in hooks
	var color := Color(0.95, 0.62, 0.2) if batted else Color(0.42, 0.24, 0.3)
	for i in 11:
		var way := Vector2.from_angle(i * TAU / 11.0 + time * 6.0)
		Paint.spike(self, way * 7.0, way * 17.5, 2.6, color.lightened(0.22), 0.22)
	Paint.ball(self, Vector2.ZERO, Vector2(10.5, 10.5), color)
	for i in 6:
		var way := Vector2.from_angle(i * TAU / 6.0 + time * 6.0) * 5.0
		Paint.spike(self, way, way * 1.9, 2.0, color.lightened(0.35), 0.22)
