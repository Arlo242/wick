extends "res://enemies/drip.gd"
## It hides in the dark, and all you see is a small light. Swim too close and
## it opens its jaws, then lunges. Afterwards it is out of breath for a while.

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
	var skin := Color(0.2, 0.24, 0.4).lerp(Color.WHITE, flash)
	var edge := Color(0.42, 0.5, 0.72)
	var ink := Color(0.08, 0.06, 0.14)
	var see := lerpf(0.16, 1.0, seen)
	var tilt := way.angle() if way.x >= 0.0 else PI - way.angle()
	if state not in ["open", "lunge"]:
		tilt = 0.0
	draw_set_transform(Vector2.ZERO, tilt * facing, Vector2(facing, 1.0) * big)
	# Tail and fins
	var wag := sin(time * (16.0 if state == "lunge" else 5.0)) * 8.0
	draw_colored_polygon(PackedVector2Array([Vector2(-32, 0), Vector2(-60, -19 + wag), Vector2(-50, wag * 0.6), Vector2(-60, 19 + wag)]), Color(edge.darkened(0.25), see))
	draw_colored_polygon(PackedVector2Array([Vector2(-18, -22), Vector2(-28, -40), Vector2(4, -29)]), Color(edge.darkened(0.25), see))
	# The body, with its mouth cut out in front
	var gape := jaw * 24.0
	var body := PackedVector2Array([Vector2(8, 1)])
	body.append(Vector2(37, -6 - gape * 0.75))
	for i in 15:
		var a := lerpf(-0.55 - jaw * 0.45, -PI * 2.0 + 0.6 + jaw * 0.45, i / 14.0)
		body.append(Vector2(cos(a) * 38.0, sin(a) * 30.0))
	body.append(Vector2(35, 8 + gape * 0.75))
	draw_colored_polygon(PackedVector2Array([Vector2(4, -10), Vector2(30, -14 - gape * 0.5), Vector2(30, 14 + gape * 0.5), Vector2(4, 12)]), Color(0.36, 0.08, 0.16, see))
	draw_colored_polygon(body, Color(skin, see))
	body.append(body[0])
	draw_polyline(body, Color(edge, see), 2.5)
	for i in 4:
		var x := 14.0 + i * 6.5
		var t := (x - 8.0) / 29.0
		var top := lerpf(1.0, -6.0 - gape * 0.75, t)
		var low := lerpf(1.0, 8.0 + gape * 0.75, t)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 3.0, top), Vector2(x + 3.0, top - 1.5), Vector2(x, top + 4.0 + 9.0 * jaw)]), Color(0.95, 0.97, 0.88, see))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 3.0, low), Vector2(x + 3.0, low + 1.5), Vector2(x, low - 4.0 - 9.0 * jaw)]), Color(0.95, 0.97, 0.88, see))
	draw_circle(Vector2(10, -16), 7.0, Color(0.95, 0.95, 0.7, see))
	draw_circle(Vector2(12, -15), 3.0, Color(ink, see))
	draw_line(Vector2(2, -25), Vector2(19, -20), Color(ink, see), 3.5)
	# The light on its forehead always shows
	var lure := Vector2(44, -40 + sin(time * 2.2) * 4.0)
	draw_polyline(PackedVector2Array([Vector2(4, -28), Vector2(14, -50), Vector2(34, -53), lure]), Color(edge, maxf(see, 0.4)), 3.0)
	draw_circle(lure, 20.0 + sin(time * 4.0) * 2.0, Color(glow, 0.16))
	draw_circle(lure, 11.0, Color(glow, 0.35))
	draw_circle(lure, 6.0, glow)
	if state == "dizzy":
		for i in 4:
			var turn := time * 5.0 + i * TAU / 4.0
			draw_circle(Vector2(6, -44) + Vector2(cos(turn) * 26.0, sin(turn) * 7.0), 3.5, Color(1.0, 0.92, 0.45))
	draw_set_transform(Vector2.ZERO)


func _angry() -> bool:
	return false
