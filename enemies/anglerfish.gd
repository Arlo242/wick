extends "res://enemies/drip.gd"
## It hides in the dark, and all you see is a small light. Swim too close and
## it opens its jaws, then lunges. Afterwards it is out of breath for a while.

const Paint := preload("res://enemies/paint.gd")

@export var sees_from := 300.0
@export var lunge_speed := 640.0
@export var big := 1.0

var harmless := false  # touching it while it is out of breath does not hurt
var state := "lurk"
var state_left := 0.0
var seen := 0.0        # 0 = hidden in the dark, 1 = in plain sight
var jaw := 0.0
var way := Vector2.LEFT
var home := Vector2.ZERO
var water := Rect2()


func _ready() -> void:
	super()
	home = position
	water = _my_water()


func _physics_process(delta: float) -> void:
	if dead:
		return
	state_left -= delta
	knocked_left = maxf(knocked_left - delta, 0.0)
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	# Only its bite hurts, not bumping into it while it gets ready
	harmless = state in ["tired", "dizzy"] or (state == "open" and state_left > 0.12)
	_act(player.global_position + Vector2(0, -28), player, delta)
	move_and_slide()
	position = position.clamp(water.position, water.end)


func _act(wick: Vector2, player: Node2D, delta: float) -> void:
	var wish := Vector2.ZERO
	match state:
		"lurk":
			wish = (home - position).limit_length(speed) + Vector2(0, sin(time * 1.6) * 12.0)
			facing = signf(wick.x - global_position.x) if wick.x != global_position.x else facing
			if state_left <= 0.0 and not player.dead and global_position.distance_to(wick) < sees_from:
				_open(wick, 0.5)
		"open":
			if state_left > 0.12:
				_look_at(wick)
			if state_left <= 0.0:
				_lunge(0.5)
		"lunge":
			velocity = way * lunge_speed
			if state_left <= 0.0 or is_on_wall() or is_on_floor() or is_on_ceiling():
				_change("tired", 1.3)
			return
		"tired":
			if state_left <= 0.0:
				_change("lurk", 0.7)
	if knocked_left <= 0.0:
		velocity = velocity.move_toward(wish, 900.0 * delta)


func _open(wick: Vector2, seconds: float) -> void:
	_look_at(wick)
	_change("open", seconds)
	Sfx.play("breath")


func _lunge(seconds: float) -> void:
	_change("lunge", seconds)
	Sfx.play("dash")


func _look_at(wick: Vector2) -> void:
	way = global_position.direction_to(wick)
	facing = signf(way.x) if way.x != 0.0 else facing


func _change(new_state: String, seconds: float) -> void:
	state = new_state
	harmless = state in ["tired", "dizzy"]
	state_left = seconds


func take_hit(damage: int, direction: Vector2) -> void:
	super(damage, direction)
	if state != "lunge":
		velocity = direction * 260.0
	seen = 1.0


## The water it lives in, so it never swims out.
func _my_water() -> Rect2:
	for thing in get_parent().get_children():
		if "leap_height" in thing and Rect2(thing.position, thing.size).has_point(position):
			return Rect2(thing.position, thing.size).grow(-34.0)
	return Rect2(Vector2(-9999, -9999), Vector2(99999, 99999))


func _process(delta: float) -> void:
	super(delta)
	seen = move_toward(seen, 0.0 if state == "lurk" else 1.0, delta * (0.8 if state == "lurk" else 7.0))
	jaw = move_toward(jaw, {"open": 1.0, "lunge": 0.75, "tired": 0.35}.get(state, 0.12), delta * 6.0)


func _draw() -> void:
	var glow := Color(0.65, 1.0, 0.8) if not _angry() else Color(1.0, 0.5, 0.45)
	var see := lerpf(0.16, 1.0, seen)
	var skin := Color(Color(0.25, 0.2, 0.24).lerp(Color.WHITE, flash), see)
	var fin := Color(0.5, 0.36, 0.36, see)
	var bone := Color(0.93, 0.92, 0.8, see)
	var tilt := way.angle() if way.x >= 0.0 else PI - way.angle()
	if state not in ["open", "lunge"]:
		tilt = 0.0
	draw_set_transform(Vector2.ZERO, tilt * facing, Vector2(facing, 1.0) * big)
	# Ragged fins with bony rays
	var wag := sin(time * (16.0 if state == "lunge" else 5.0)) * 8.0
	_fin(Vector2(-30, 0), [Vector2(-45, -12 + wag * 0.6), Vector2(-62, -21 + wag), Vector2(-56, -9 + wag), Vector2(-64, -2 + wag), Vector2(-56, 8 + wag), Vector2(-62, 20 + wag), Vector2(-45, 12 + wag * 0.6)], fin)
	_fin(Vector2(-14, -20), [Vector2(4, -29), Vector2(-2, -38 + wag * 0.2), Vector2(-9, -35), Vector2(-16, -43 + wag * 0.2), Vector2(-21, -35), Vector2(-30, -37 + wag * 0.2), Vector2(-28, -19)], fin)
	_fin(Vector2(-16, 20), [Vector2(-4, 27), Vector2(-14, 36 - wag * 0.2), Vector2(-20, 30), Vector2(-30, 33 - wag * 0.2), Vector2(-28, 16)], fin)
	# The body, with its mouth cut out in front
	var gape := jaw * 24.0
	draw_polygon(PackedVector2Array([Vector2(-2, 0), Vector2(30, -14 - gape * 0.5), Vector2(33, 0), Vector2(30, 14 + gape * 0.5)]),
		PackedColorArray([Color(0.05, 0.01, 0.04, see), Color(0.42, 0.1, 0.14, see), Color(0.2, 0.03, 0.07, see), Color(0.42, 0.1, 0.14, see)]))
	var body := PackedVector2Array([Vector2(8, 1), Vector2(22, -3 - gape * 0.42), Vector2(38, -6 - gape * 0.75)])
	for i in 33:
		var a := lerpf(-0.55 - jaw * 0.45, -PI * 2.0 + 0.6 + jaw * 0.45, i / 32.0)
		var lump := 1.0 + 0.012 * sin(a * 9.0)
		body.append(Vector2(cos(a) * 38.0, sin(a) * 30.0) * lump)
	body.append(Vector2(37, 9 + gape * 0.75))
	body.append(Vector2(22, 4 + gape * 0.42))
	Paint.fill(self, body, Vector2(-8, 0), func(spot: Vector2) -> Color: return Paint.shade(skin, spot))
	# Blotchy skin with warts, and wrinkles behind the jaw
	for i in 26:
		var spot := Vector2.from_angle(i * 2.39996) * sqrt((i + 0.5) / 26.0)
		var at := Vector2(-9, 0) + spot * Vector2(25, 24)
		if at.x > 2.0 and absf(at.y) < 9.0 + gape * 0.3:
			continue
		Paint.ball(self, at, Vector2(1.4 + i % 3, 1.2 + i % 3 * 0.8), skin.lightened(0.14) if i % 2 else skin.darkened(0.3))
	for i in 3:
		draw_polyline(Paint.bend(Vector2(0 - i * 7, -14 - i), Vector2(-9 - i * 7, 1), Vector2(0 - i * 7, 16 + i), 8), Color(0.05, 0.03, 0.06, 0.55 * see), 1.6, true)
	# Lips, and long teeth like needles
	for up in [-1.0, 1.0]:
		var lip := Vector2(38, -6 - gape * 0.75) if up < 0.0 else Vector2(37, 9 + gape * 0.75)
		for i in 8:
			var t := 0.2 + i * 0.11
			var root := Vector2(8, 1).lerp(lip, t)
			var long := (5.0 + 10.0 * jaw) * (1.25 if i % 3 == 1 else 0.75) * (0.7 + t * 0.4)
			Paint.spike(self, root, root + Vector2(-2.5, -up * long), 1.7, bone, 0.12 * up)
		Paint.tube(self, PackedVector2Array([Vector2(8, 1), Vector2(8, 1).lerp(lip, 0.5) + Vector2(0, up), lip]), [2.0, 2.8, 2.2], skin.lightened(0.1))
	# A small, milky eye that hardly sees
	Paint.ball(self, Vector2(10, -17), Vector2(9, 8), skin.darkened(0.15))
	Paint.eye(self, Vector2(11, -17), 5.6, Vector2(0.4, 0.2), Color(Color(0.62, 0.8, 0.78) if not _angry() else Color(0.95, 0.25, 0.15), see), Color(0.86, 0.9, 0.8, see))
	Paint.tube(self, Paint.bend(Vector2(1, -24), Vector2(11, -27), Vector2(20, -20), 5), [1.0, 2.4, 3.0, 2.8, 2.0, 1.0], skin.darkened(0.2))
	# The light on its forehead always shows
	var lure := Vector2(44, -40 + sin(time * 2.2) * 4.0)
	var rod := Color(0.4, 0.3, 0.32, maxf(see, 0.4))
	var stalk := Paint.bend(Vector2(2, -28), Vector2(16, -66), lure + Vector2(0, -7), 10)
	Paint.tube(self, stalk, Paint.taper(2.4, 1.1, 10), rod)
	for i in 4:
		var way_out := Vector2.from_angle(PI * (0.2 + i * 0.2))
		draw_polyline(Paint.bend(lure, lure + way_out * 9.0, lure + way_out * 14.0 + Vector2(sin(time * 3.0 + i) * 3.0, 3), 4), Color(glow, 0.55), 1.1, true)
	for ring in 5:
		draw_circle(lure, 7.0 + ring * 4.0 + sin(time * 4.0), Color(glow, 0.09))
	Paint.ball(self, lure, Vector2(6.4, 7.0), glow.darkened(0.08))
	draw_circle(lure + Vector2(0, 0.5), 3.2, Color(1, 1, 0.94))
	if state == "dizzy":
		for i in 4:
			var turn := time * 5.0 + i * TAU / 4.0
			draw_circle(Vector2(6, -44) + Vector2(cos(turn) * 26.0, sin(turn) * 7.0), 3.5, Color(1.0, 0.92, 0.45))
	draw_set_transform(Vector2.ZERO)


func _angry() -> bool:
	return false


## A torn, thin fin, spread out from one spot.
func _fin(root: Vector2, tips: Array, color: Color) -> void:
	for i in tips.size() - 1:
		draw_polygon(PackedVector2Array([root, tips[i], tips[i + 1]]), PackedColorArray([color.darkened(0.4), Color(color, color.a * 0.55), Color(color, color.a * 0.55)]))
	for tip: Vector2 in tips:
		draw_line(root, tip, Color(color.lightened(0.15), color.a * 0.8), 1.2, true)
