extends Node2D
## A springy mushroom. Land on top of it and it throws Wick high into the air.
## Its position is where the stem meets the ground.

## How hard it throws. 1250 is about 350 pixels high, twice a normal jump.
@export var bounce_speed := 1250.0

const TALL := 34.0   # from the ground to the top of the cap
const WIDE := 44.0   # from the middle to the edge

var squash := 0.0
var time := 0.0


func _ready() -> void:
	z_index = 2
	time = position.x


func _physics_process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null or player.velocity.y < 60.0:
		return
	var spot: Vector2 = player.global_position - global_position
	if absf(spot.x) < WIDE + 10.0 and spot.y > -TALL - 6.0 and spot.y < -TALL + 20.0:
		player.bounce(bounce_speed)
		squash = 1.0
		Sfx.play("boing")


func _process(delta: float) -> void:
	time += delta
	squash = move_toward(squash, 0.0, delta * 2.2)
	queue_redraw()


func _draw() -> void:
	var wobble := sin(squash * 16.0) * squash
	var top := TALL - wobble * 16.0
	var wide := WIDE + wobble * 12.0
	var stem := Color(0.93, 0.87, 0.78)
	draw_colored_polygon(PackedVector2Array([Vector2(-13, 0), Vector2(-9, -top + 6), Vector2(9, -top + 6), Vector2(13, 0)]), stem)
	draw_line(Vector2(-7, 0), Vector2(-5, -top + 8), stem.darkened(0.25), 3.0)
	var cap := PackedVector2Array()
	for i in 21:
		var a := PI + PI * i / 20.0
		cap.append(Vector2(cos(a) * wide, -top + 12.0 + sin(a) * (20.0 - wobble * 8.0)))
	# Gills, the cap, and pale spots
	draw_colored_polygon(PackedVector2Array([Vector2(-wide, -top + 12), Vector2(wide, -top + 12), Vector2(wide * 0.6, -top + 18), Vector2(-wide * 0.6, -top + 18)]), Color(0.98, 0.78, 0.66))
	draw_colored_polygon(cap, Color(0.95, 0.36, 0.42).lerp(Color.WHITE, squash * 0.4))
	draw_polyline(cap, Color(1.0, 0.62, 0.6), 2.5)
	for i in 4:
		draw_circle(Vector2((i - 1.5) * wide * 0.42, -top + (1.0 if i % 3 == 0 else -3.0)), 4.5 - (i % 2) * 1.5, Color(1.0, 0.93, 0.86))
	if squash <= 0.0:
		# Little arrows floating up show that it is springy
		var rise := fmod(time * 0.8, 1.0)
		var at := Vector2(0, -top - 22.0 - rise * 18.0)
		draw_polyline(PackedVector2Array([at + Vector2(-8, 6), at, at + Vector2(8, 6)]), Color(1.0, 0.85, 0.75, sin(rise * PI) * 0.7), 2.5)
