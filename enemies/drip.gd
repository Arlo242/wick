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
		get_tree().call_group("player", "add_beads", beads)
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
	draw_polyline(body, Color(0.55, 0.92, 1.0), 2.5)
	for x in [2.0, 14.0]:
		var eye := Vector2(facing * x, -17)
		draw_circle(eye, 5.0, Color(0.9, 1.0, 1.0))
		draw_circle(eye + Vector2(facing * 1.8, 1), 2.4, Color(0.05, 0.1, 0.2))
		draw_line(eye + Vector2(-5, -5.0 if x * facing > 8 else -7.0), eye + Vector2(5, -7.0 if x * facing > 8 else -5.0), Color(0.05, 0.15, 0.25), 2.0)
