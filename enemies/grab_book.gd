extends "res://enemies/drip.gd"
## It looks like a big book somebody dropped. Step on it and tentacles shoot
## out, hold Wick tight, and shriek so that every enemy in the room comes.
## Jump again and again to tear free, or hit the book until it lets go.

const Alarm := preload("res://enemies/alarm.gd")

## How long it holds on. If Wick is still stuck then, it squeezes: one flame.
@export var holds_for := 2.8
## How many jumps it takes to tear free.
@export var tugs_needed := 6
## How long the enemies in the room keep hunting Wick.
@export var alert_seconds := 9.0

var harmless := true     # the cover itself never hurts
var state := "shut"      # "shut", "hold" or "tired"
var state_left := 0.0
var tugs := 0
var out := 0.0           # how far the tentacles are out, from 0 to 1
var jerk := 0.0          # wobbles when Wick pulls
var player: Node2D


func _physics_process(delta: float) -> void:
	velocity = Vector2(0.0, minf(velocity.y + 2200.0 * delta, 900.0))
	move_and_slide()
	state_left -= delta
	player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	if dead:
		_let_go()
		return
	match state:
		"shut":
			var gap: Vector2 = player.global_position - global_position
			if absf(gap.x) < 40.0 and absf(gap.y) < 14.0 and player.is_on_floor() and player.can_be_held():
				_grab()
		"hold":
			if player.held_by != self or player.dead or player.frozen:
				_let_go()
			elif state_left <= 0.0:
				_let_go()
				player.take_damage(Vector2(0, -430))
		"tired":
			if state_left <= 0.0:
				state = "shut"


func _grab() -> void:
	state = "hold"
	state_left = holds_for
	tugs = 0
	player.hold_still(self)
	Sfx.play("shriek")
	get_tree().call_group("main", "add_shake", 7.0)
	for other in get_parent().get_children():
		if other != self and "beads" in other and "dead" in other and not other.dead and not other.has_node("Alarm"):
			var alarm := Alarm.new()
			alarm.name = "Alarm"
			alarm.left = alert_seconds
			other.add_child(alarm)


## Wick calls this each time he jumps while he is stuck.
func tug() -> void:
	tugs += 1
	jerk = 1.0
	Sfx.play("paper")
	if tugs >= tugs_needed:
		_let_go()
		player.velocity = Vector2(player.facing * 260.0, -520.0)
		player.safe_left = maxf(player.safe_left, 0.5)


func _let_go() -> void:
	if state == "hold":
		state = "tired"
		state_left = 3.0
	if player and player.held_by == self:
		player.held_by = null


func take_hit(damage: int, direction: Vector2) -> void:
	super(damage, direction)
	jerk = 1.0


func _process(delta: float) -> void:
	super(delta)
	out = move_toward(out, 1.0 if state == "hold" else 0.0, delta * (9.0 if state == "hold" else 3.5))
	jerk = move_toward(jerk, 0.0, delta * 5.0)


func _draw() -> void:
	var cover := Color(0.34, 0.2, 0.5).lerp(Color.WHITE, flash)
	var dark := cover.darkened(0.4)
	var page := Color(0.93, 0.86, 0.72).lerp(Color.WHITE, flash)
	var ink := Color(0.12, 0.08, 0.16)
	var gold := Color(0.95, 0.74, 0.36)
	if out < 0.08:
		# Lying shut. Look closely: the clasp is an eye, and something peeks out
		draw_rect(Rect2(-44, -5, 88, 5), dark)
		draw_rect(Rect2(-40, -15, 82, 10), page)
		for y in [-12.5, -10.0, -7.5]:
			draw_line(Vector2(-40, y), Vector2(42, y), Color(0.68, 0.58, 0.48), 1.0)
		draw_rect(Rect2(-44, -21, 88, 6), cover)
		draw_rect(Rect2(-44, -21, 7, 21), cover)
		draw_line(Vector2(-44, -21), Vector2(44, -21), cover.lightened(0.3), 1.5)
		for x in [-36.0, 38.0]:
			draw_rect(Rect2(x - 6, -21, 12, 6), gold)
		draw_circle(Vector2(4, -13), 7.5, gold)
		var lid := 0.6 + 4.6 * clampf(sin(time * 0.9) * 3.0 - 1.6, 0.0, 1.0)
		draw_circle(Vector2(4, -13), 5.0, ink)
		draw_rect(Rect2(0, -13 - lid / 2.0, 8, lid), Color(0.75, 1.0, 0.5))
		var peek := maxf(sin(time * 1.3), 0.0) * 13.0
		if peek > 1.0:
			_tentacle(Vector2(40, -10), Vector2(46 + peek * 0.5, -8), Vector2(43 + peek, -13 - peek * 0.4 + sin(time * 5.0) * 2.0), 3.5)
		return
	# Wide open, with the dark between its pages
	draw_colored_polygon(PackedVector2Array([Vector2(-62, 0), Vector2(62, 0), Vector2(56, -8), Vector2(0, -3), Vector2(-56, -8)]), cover)
	for side in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(side * 4, -4), Vector2(side * 54, -9), Vector2(side * 50, -17), Vector2(side * 26, -19), Vector2(side * 4, -11)]), page)
		draw_line(Vector2(side * 16, -14), Vector2(side * 46, -13), Color(0.6, 0.5, 0.45), 1.5)
	draw_circle(Vector2(0, -9), 12.0, ink)
	var grip := out * out
	var shake := sin(time * 40.0) * 5.0 * jerk
	# Loose ones waving behind
	for i in 4:
		var side := -1.0 if i % 2 == 0 else 1.0
		var tall := (60.0 + i * 12.0) * out
		var sway := sin(time * 4.0 + i * 1.9) * 13.0
		_tentacle(Vector2(side * (4 + i * 3), -8), Vector2(side * (34 + i * 9) + sway * 0.4, -tall * 0.5), Vector2(side * (24 + i * 10) + sway, -tall), 6.5)
	# These three wrap around Wick
	for i in 3:
		var side := 1.0 if i % 2 == 0 else -1.0
		var y := -14.0 - i * 13.0
		var end := Vector2(-side * 19.0 + shake, y - 3.0) * Vector2(grip, 1.0)
		_tentacle(Vector2(side * 14, -8), Vector2(side * (42 - i * 4) + shake, y - 4.0), end, 6.0)
	if state == "hold":
		var font := ThemeDB.fallback_font
		var y := -118.0 - absf(sin(time * 9.0)) * 5.0
		draw_string_outline(font, Vector2(-120, y), "Keep jumping!", HORIZONTAL_ALIGNMENT_CENTER, 240, 20, 6, ink)
		draw_string(font, Vector2(-120, y), "Keep jumping!", HORIZONTAL_ALIGNMENT_CENTER, 240, 20, Color(1, 0.95, 0.82))
		draw_rect(Rect2(-36, -112, 72, 6), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-36, -112, 72.0 * tugs / tugs_needed, 6), Color(0.75, 1.0, 0.5))


## A bendy arm that gets thinner towards the tip, with suckers along it.
func _tentacle(from: Vector2, bend: Vector2, tip: Vector2, thick: float) -> void:
	var skin := Color(0.42, 0.22, 0.62).lerp(Color.WHITE, flash)
	var points: Array[Vector2] = []
	for i in 15:
		var t := i / 14.0
		points.append(from.lerp(bend, t).lerp(bend.lerp(tip, t), t))
	for i in 15:
		draw_circle(points[i], thick * (1.0 - i / 19.0) + 1.6, Color(0.14, 0.07, 0.22))
	for i in 15:
		draw_circle(points[i], thick * (1.0 - i / 19.0), skin)
	for i in range(2, 14, 2):
		draw_circle(points[i] + Vector2(0, thick * 0.3), thick * 0.3 * (1.0 - i / 24.0), Color(0.86, 0.62, 0.95))
