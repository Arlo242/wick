extends "res://enemies/drip.gd"
## A fiery little fish. It hides in the lava and leaps straight up when Wick
## is near. Put it in a lava pool: it always lands where it started.

const Paint := preload("res://enemies/paint.gd")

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
	var skin := Color(0.86, 0.3, 0.1).lerp(Color.WHITE, flash)
	var fin := Color(1.0, 0.62, 0.2)
	var up := -1.0 if velocity.y < 0.0 else 1.0
	draw_circle(Vector2(0, -14), 34.0, Color(1.0, 0.5, 0.1, 0.13))
	draw_set_transform(Vector2(0, -14), 0.0, Vector2(1.0, up))
	var wag := sin(time * 22.0) * 6.0
	# It is drawn nose down, and turned over on the way up. Fins have thin rays
	var tail := PackedVector2Array([Vector2(wag * 0.2, -15), Vector2(-9 + wag * 0.8, -27), Vector2(-17 + wag * 1.2, -39), Vector2(-7 + wag, -34), Vector2(wag * 0.9, -30), Vector2(7 + wag, -34), Vector2(17 + wag * 1.2, -39), Vector2(9 + wag * 0.8, -27)])
	var fins := [[tail, Vector2(wag * 0.4, -20)]]
	for side in [-1.0, 1.0]:
		fins.append([PackedVector2Array([Vector2(side * 10, -9), Vector2(side * 23, -20 + wag * 0.5), Vector2(side * 31, -17 + wag * 0.6), Vector2(side * 27, -9 + wag * 0.4), Vector2(side * 20, -1), Vector2(side * 10, 4)]), Vector2(side * 11, -3)])
	for one in fins:
		var root: Vector2 = one[1]
		Paint.fill(self, one[0], root, func(spot: Vector2) -> Color: return Color(fin.lightened(0.35 * spot.length()).darkened(0.35 * (1.0 - spot.length())), 1.0 - 0.35 * spot.length()))
		for corner: Vector2 in one[0]:
			draw_line(root, root.lerp(corner, 0.95), Color(0.5, 0.12, 0.05, 0.6), 1.0, true)
	var body := PackedVector2Array()
	for i in 26:
		var a := TAU * i / 26.0
		body.append(Vector2(cos(a) * (14.5 + 1.5 * sin(a)), sin(a) * 22.0))
	Paint.solid(self, body, Vector2.ZERO, skin)
	# Rows of scales, glowing at the seams
	for row in 6:
		var y := -17.0 + row * 4.6
		var half := 14.0 * sqrt(maxf(1.0 - pow(y / 22.0, 2.0), 0.0)) - 2.5
		var many := int(half / 2.6)
		for i in many:
			var x := lerpf(-half, half, (i + 0.5) / many)
			draw_arc(Vector2(x, y), 3.0, -0.1, PI + 0.1, 6, Color(1.0, 0.72, 0.28, 0.6), 1.1, true)
	# A hard skull, gills, and an eye on each side
	for side in [-1.0, 1.0]:
		draw_polyline(Paint.bend(Vector2(side * 13, 2), Vector2(side * 6, 4), Vector2(side * 4, 12), 6), Color(0.35, 0.06, 0.05, 0.85), 1.8, true)
		Paint.eye(self, Vector2(side * 9.0, 9), 4.4, Vector2(side * 0.3, 0.7), Color(1.0, 0.75, 0.2), Color(1.0, 0.9, 0.62))
	Paint.ball(self, Vector2(0, 18.5), Vector2(5.5, 3.2), Color(0.3, 0.05, 0.05))
	for x in [-3.4, -1.1, 1.1, 3.4]:
		Paint.spike(self, Vector2(x, 16.5), Vector2(x, 21.0), 1.1, Color(1.0, 0.95, 0.8))
	draw_set_transform(Vector2.ZERO)
