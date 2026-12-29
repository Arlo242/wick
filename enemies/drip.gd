extends CharacterBody2D
## A blob of cave water. It crawls along and turns around at walls and edges.

@export var health := 3
@export var speed := 70.0
## How many embers Wick gets for each hit.
@export var embers_per_hit := 1
## Wax beads dropped when beaten. The smith takes these as money.
@export var beads := 2
@export var starts_facing := -1.0

var dead := false
var facing := -1.0
var knocked_left := 0.0
var flash := 0.0
var time := 0.0


func _ready() -> void:
	add_to_group("zappable")
	facing = starts_facing
	time = position.x


func _physics_process(delta: float) -> void:
	velocity.y = minf(velocity.y + 2200.0 * delta, 900.0)
	knocked_left = maxf(knocked_left - delta, 0.0)
	if dead:
		velocity.x = 0.0
	elif knocked_left > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 1400.0 * delta)
		if is_on_floor() and not _floor_at(signf(velocity.x)):
			velocity.x = 0.0
	else:
		if is_on_floor() and (is_on_wall() and get_wall_normal().x * facing < 0.0 or not _floor_at(facing)):
			facing = -facing
		velocity.x = facing * speed
	move_and_slide()


func _process(delta: float) -> void:
	time += delta
	flash = maxf(flash - delta * 6.0, 0.0)
	queue_redraw()


func take_hit(damage: int, direction: Vector2) -> void:
	if dead:
		return
	health -= damage
	flash = 1.0
	knocked_left = 0.25
	velocity.x = direction.x * 340.0
	Sfx.play("hit")
	$Splash.restart()
	if health <= 0:
		dead = true
		get_tree().call_group("main", "enemy_beaten", self)
		collision_layer = 0
		Sfx.play("splat")
		var tween := create_tween()
		tween.tween_property(self, "scale", Vector2(1.7, 0.08), 0.16)
		tween.tween_property(self, "modulate:a", 0.0, 0.35)
		tween.tween_callback(queue_free)


func _floor_at(side: float) -> bool:
	var from := global_position + Vector2(side * 28.0, -8)
	var ray := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 26), 1)
	return not get_world_2d().direct_space_state.intersect_ray(ray).is_empty()


func _draw() -> void:
	var squish := sin(time * 6.0) * 3.0
	var wide := 26.0 + squish
	var tall := 38.0 - squish
	var body := PackedVector2Array()
	for i in 25:
		var a := PI + PI * i / 24.0
		var point := Vector2(cos(a) * wide, sin(a) * tall)
		# Pull the top into a droplet point that leans backwards
		var peak := pow(maxf(-sin(a), 0.0), 8.0)
		body.append(point + Vector2(-facing * 9.0 * peak, -9.0 * peak))
	draw_colored_polygon(body, Color(0.2, 0.52, 0.72).lerp(Color.WHITE, flash))
	# Darker and lighter water inside, with bubbles rising through it
	draw_circle(Vector2(facing * -5.0, -10), 9.0, Color(0.1, 0.34, 0.55, 0.7))
	draw_circle(Vector2(facing * 6.0, -14), 11.0, Color(0.32, 0.68, 0.86, 0.5))
	for i in 4:
		var rise := fmod(time * 0.5 + i * 0.27, 1.0)
		draw_arc(Vector2((i - 1.5) * 8.0, -4.0 - rise * 22.0), 1.8 + i % 2, 0, TAU, 8, Color(0.75, 0.97, 1.0, 0.7 * (1.0 - rise)), 1.2)
	draw_polyline(body, Color(0.55, 0.92, 1.0), 2.5)
	draw_arc(Vector2(-facing * 2.0, -14), 17.0, PI + 0.5 if facing > 0.0 else -1.2, PI + 1.2 if facing > 0.0 else -0.5, 8, Color(0.9, 1.0, 1.0, 0.85), 3.0)
	# A puddle it drags along, and a grumpy mouth
	for x in [-24.0, -12.0, 0.0, 12.0, 24.0]:
		draw_circle(Vector2(x + sin(time * 4.0 + x) * 2.0, -2), 4.5, Color(0.3, 0.66, 0.84).lerp(Color.WHITE, flash))
	draw_arc(Vector2(facing * 9.0, -5), 4.0, PI + 0.4, TAU - 0.4, 7, Color(0.05, 0.15, 0.25), 2.0)
	for x in [2.0, 14.0]:
		var eye := Vector2(facing * x, -17)
		draw_circle(eye, 5.0, Color(0.9, 1.0, 1.0))
		draw_circle(eye + Vector2(facing * 1.8, 1), 2.4, Color(0.05, 0.1, 0.2))
		draw_line(eye + Vector2(-5, -5.0 if x * facing > 8 else -7.0), eye + Vector2(5, -7.0 if x * facing > 8 else -5.0), Color(0.05, 0.15, 0.25), 2.0)
