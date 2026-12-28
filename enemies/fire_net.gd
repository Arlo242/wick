extends Node2D
## A burning net thrown by a candle keeper. It flies in an arc, spreads out
## where it lands, and burns there for a moment. Keep away from it!

const GRAVITY := 1300.0

var velocity := Vector2.ZERO
var landed := false
var burn_left := 0.9
var time := 0.0


func _ready() -> void:
	z_index = 5


func _physics_process(delta: float) -> void:
	time += delta
	if landed:
		burn_left -= delta
		modulate.a = clampf(burn_left / 0.3, 0.0, 1.0)
		if burn_left <= 0.0:
			queue_free()
			return
	else:
		velocity.y += GRAVITY * delta
		var ray := PhysicsRayQueryParameters2D.create(global_position, global_position + velocity * delta + Vector2(0, 8), 1)
		var ground := get_world_2d().direct_space_state.intersect_ray(ray)
		position += velocity * delta
		if not ground.is_empty():
			landed = true
			global_position = ground.position
			Sfx.play("fizzle")
		elif time > 4.0:
			queue_free()
			return
	var player := get_tree().get_first_node_in_group("player")
	if player and (not landed or burn_left > 0.3):
		var gap: Vector2 = (player.global_position + Vector2(0, -25) - global_position).abs()
		var reach := Vector2(46, 36) if landed else Vector2(30, 40)
		if gap.x < reach.x and gap.y < reach.y:
			player.hurt_from(global_position.x)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not landed:
		draw_circle(Vector2.ZERO, 32.0, Color(1.0, 0.45, 0.1, 0.18))
		draw_net(self, Vector2.ZERO, 22.0, time, 1.0)
		return
	# Spread out flat and burning
	for i in 5:
		draw_line(Vector2(-42 + i * 21, 0), Vector2(-30 + i * 15, -7), Color(0.95, 0.5, 0.2), 2.0)
	draw_line(Vector2(-42, -2), Vector2(42, -2), Color(1.0, 0.7, 0.3), 3.0)
	for i in 8:
		var x := -38.0 + i * 11.0
		var tall := 17.0 + sin(time * 16.0 + i * 1.9) * 7.0
		draw_colored_polygon(PackedVector2Array([Vector2(x - 7, 0), Vector2(x + sin(time * 9.0 + i) * 3.0, -tall), Vector2(x + 7, 0)]), Color(1.0, 0.45, 0.12, 0.9))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 3.5, 0), Vector2(x, -tall * 0.55), Vector2(x + 3.5, 0)]), Color(1.0, 0.82, 0.35))


## The keeper uses this too, for the net on its pole.
static func draw_net(on: CanvasItem, middle: Vector2, size: float, clock: float, hot: float) -> void:
	var rope := Color(0.7, 0.32, 0.16).lerp(Color(1.0, 0.72, 0.3), hot)
	for i in 3:
		var off := (i - 1) * size * 0.55
		var half := sqrt(size * size - off * off)
		on.draw_line(middle + Vector2(off, -half), middle + Vector2(off, half), rope, 1.8)
		on.draw_line(middle + Vector2(-half, off), middle + Vector2(half, off), rope, 1.8)
	on.draw_arc(middle, size, 0, TAU, 20, rope.lightened(0.2), 3.0)
	for i in 6:
		var foot := middle + Vector2.from_angle(i * TAU / 6.0 + clock) * size
		var tall := (6.0 + sin(clock * 14.0 + i * 2.0) * 3.0) * (0.6 + hot * 0.8)
		on.draw_colored_polygon(PackedVector2Array([foot + Vector2(-3.5, 1), foot + Vector2(0, -tall), foot + Vector2(3.5, 1)]), Color(1.0, 0.5, 0.15))
