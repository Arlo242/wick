extends "res://enemies/drip.gd"
## A fiery little fish. It hides in the lava and leaps straight up when Wick
## is near. Put it in a lava pool: it always lands where it started.

@export var leap_height := 420.0
## Seconds between leaps.
@export var rest := 1.5

var harmless := true   # deep in the lava, where nothing can reach it
var home := Vector2.ZERO
var rest_left := 0.0
var leaping := false


func _ready() -> void:
	super()
	home = position
	rest_left = 0.4 + fmod(position.x * 0.013, 1.0)


func _physics_process(delta: float) -> void:
	if dead:
		return
	if leaping:
		velocity.y += 1300.0 * delta
		position.y += velocity.y * delta
		if position.y >= home.y and velocity.y > 0.0:
			position = home
			leaping = false
			harmless = true
			rest_left = rest
			Sfx.play("fizzle")
		return
	var player := get_tree().get_first_node_in_group("player")
	if player == null or absf(player.global_position.x - global_position.x) > 620.0:
		return
	rest_left -= delta
	if rest_left <= 0.0:
		leaping = true
		harmless = false
		facing = signf(player.global_position.x - global_position.x)
		velocity = Vector2(0, -sqrt(2.0 * 1300.0 * leap_height))
		Sfx.play("splash")


func take_hit(damage: int, direction: Vector2) -> void:
	if harmless:
		return
	super(damage, direction)
	velocity = Vector2(0, maxf(velocity.y, 60.0))


func _draw() -> void:
	if not leaping and not dead:
		# Bubbles show where it will jump out
		var soon := clampf(1.0 - rest_left / 0.7, 0.0, 1.0)
		for i in 3:
			var pop := fmod(time * 2.4 + i * 0.33, 1.0)
			draw_circle(Vector2((i - 1) * 11.0, -34.0 - pop * 12.0), 5.0 * (1.0 - pop) * soon, Color(1.0, 0.85, 0.4))
		return
	var skin := Color(1.0, 0.45, 0.14).lerp(Color.WHITE, flash)
	var up := -1.0 if velocity.y < 0.0 else 1.0
	draw_circle(Vector2(0, -14), 34.0, Color(1.0, 0.5, 0.1, 0.13))
	draw_set_transform(Vector2(0, -14), 0.0, Vector2(1.0, up))
	var wag := sin(time * 22.0) * 6.0
	# It is drawn nose down, and turned over on the way up
	draw_colored_polygon(PackedVector2Array([Vector2(0, -12), Vector2(-14 + wag, -36), Vector2(wag * 0.5, -28), Vector2(14 + wag, -36)]), Color(1.0, 0.75, 0.25))
	for side in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(side * 12, -6), Vector2(side * 27, -14 + wag * 0.5), Vector2(side * 13, 6)]), Color(1.0, 0.7, 0.22))
	var body := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		body.append(Vector2(cos(a) * 15.0, sin(a) * 21.0))
	draw_colored_polygon(body, skin)
	draw_polyline(body, Color(0.4, 0.1, 0.1), 2.5)
	for i in 2:
		draw_line(Vector2(-10, -9 + i * 7), Vector2(10, -9 + i * 7), Color(0.4, 0.1, 0.1, 0.7), 2.5)
	for side in [-6.0, 6.0]:
		draw_circle(Vector2(side, 8), 4.8, Color(1.0, 0.98, 0.8))
		draw_circle(Vector2(side, 9), 2.4, Color(0.2, 0.05, 0.08))
	draw_set_transform(Vector2.ZERO)
