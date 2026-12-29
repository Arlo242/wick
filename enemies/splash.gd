extends Node2D
## Things the boss sends at Wick. A "wave" slides along the ground, so jump
## it. A "rock" flies in an arc and shatters when it lands. "look" can make the
## rock an "icicle" or a "fireball".

var velocity := Vector2.ZERO
var kind := "wave"
var time_left := 2.5
var time := 0.0
var broken := false
var look := "rock"
var hang := 0.0             # a rock shakes in the roof for this long, then falls
var color := Color(0.3, 0.7, 0.92)


func _physics_process(delta: float) -> void:
	time += delta
	time_left -= delta
	if broken:
		return
	if hang > 0.0:
		hang -= delta
		time_left = 2.5
		return
	if kind == "rock":
		velocity.y += 1100.0 * delta
	position += velocity * delta
	var middle := global_position + Vector2(0, -16 if kind == "wave" else 0)
	var spot := PhysicsPointQueryParameters2D.new()
	spot.position = middle + (Vector2(0, 14) if kind == "rock" else Vector2.ZERO)
	spot.collision_mask = 1
	if time_left <= 0.0 or not get_world_2d().direct_space_state.intersect_point(spot).is_empty():
		_break()
		return
	var player := get_tree().get_first_node_in_group("player")
	if player:
		var gap: Vector2 = (player.global_position + Vector2(0, -25) - middle).abs()
		var reach := Vector2(24, 34) if kind == "wave" else Vector2(30, 40)
		if gap.x < reach.x and gap.y < reach.y:
			player.hurt_from(global_position.x)


func _process(_delta: float) -> void:
	queue_redraw()


func _break() -> void:
	broken = true
	if kind == "rock":
		Sfx.play("thud")
		get_tree().call_group("main", "add_shake", 4.0)
	time = 0.0
	create_tween().tween_property(self, "modulate:a", 0.0, 0.35)
	get_tree().create_timer(0.4).timeout.connect(queue_free)


func _draw() -> void:
	if look == "icicle" and not broken:
		_draw_icicle()
		return
	if look == "fireball" and not broken:
		_draw_fireball()
		return
	if kind == "rock":
		_draw_rock()
		return
	var way := signf(velocity.x)
	var tall := 34.0 + sin(time * 20.0) * 3.0
	draw_colored_polygon(PackedVector2Array([Vector2(-26 * way, 0), Vector2(-6 * way, -tall * 0.6),
		Vector2(12 * way, -tall), Vector2(20 * way, -tall * 0.6), Vector2(14 * way, 0)]), color)
	draw_line(Vector2(-6 * way, -tall * 0.6), Vector2(12 * way, -tall), color.lightened(0.7), 3.0)


func _draw_rock() -> void:
	if broken:
		# Pieces fly apart
		for i in 7:
			var way := Vector2.from_angle(PI + 0.3 + i * 0.42)
			draw_circle(way * time * 190.0 + Vector2(0, time * time * 500.0), 7.0 - (i % 3) * 1.5, Color(0.45, 0.48, 0.6))
		return
	if hang > 0.0:
		# Dust trickles down where it is about to fall
		for i in 6:
			var fall := fmod(time * 1.4 + i / 6.0, 1.0)
			draw_circle(Vector2(sin(i * 9.0) * 16.0, 20.0 + fall * 420.0), 3.0, Color(0.75, 0.74, 0.82, 0.7 * (1.0 - fall)))
		draw_set_transform(Vector2(sin(time * 50.0) * 2.5, 0))
	var outside := PackedVector2Array()
	var inside := PackedVector2Array()
	for i in 9:
		var corner := Vector2.from_angle(i * TAU / 9.0 + (time * 5.0 if hang <= 0.0 else 0.0)) * (24.0 + (i * 5 % 4) * 1.6)
		outside.append(corner)
		inside.append(corner * 0.84)
	draw_colored_polygon(outside, Color(0.21, 0.22, 0.29))
	draw_colored_polygon(inside, Color(0.42, 0.45, 0.56))
	draw_circle(Vector2(-5, -7), 6.0, Color(0.55, 0.58, 0.68))


func _draw_icicle() -> void:
	var sway := 0.0
	if hang > 0.0:
		sway = sin(time * 50.0) * 2.5
		for i in 5:
			var fall := fmod(time * 1.6 + i / 5.0, 1.0)
			draw_circle(Vector2(sin(i * 9.0) * 12.0, 40.0 + fall * 420.0), 2.5, Color(0.8, 0.95, 1.0, 0.7 * (1.0 - fall)))
	draw_colored_polygon(PackedVector2Array([Vector2(sway - 17, -46), Vector2(sway + 17, -46), Vector2(sway + 8, 0), Vector2(sway, 36), Vector2(sway - 8, 0)]), Color(0.5, 0.78, 0.96))
	draw_colored_polygon(PackedVector2Array([Vector2(sway - 11, -44), Vector2(sway - 1, -44), Vector2(sway - 1, 26), Vector2(sway - 6, 0)]), Color(0.86, 0.97, 1.0))


func _draw_fireball() -> void:
	for i in 6:
		var back := -velocity.normalized() * i * 9.0
		draw_circle(back + Vector2(sin(time * 20.0 + i) * i, 0), 21.0 - i * 3.0, Color(1.0, 0.3 + i * 0.05, 0.1, 0.55 - i * 0.07))
	draw_circle(Vector2.ZERO, 17.0, Color(1.0, 0.55, 0.15))
	draw_circle(Vector2.ZERO, 10.0, Color(1.0, 0.92, 0.6))
