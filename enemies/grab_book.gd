extends "res://enemies/drip.gd"
## It looks like a big book somebody dropped. Step on it and tentacles shoot
## out, hold Wick tight, and shriek so that every enemy in the room comes.
## Jump again and again to tear free, or hit the book until it lets go.

const Paint := preload("res://enemies/paint.gd")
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
	var cover := Color(0.27, 0.15, 0.36).lerp(Color.WHITE, flash)
	var page := Color(0.86, 0.76, 0.58).lerp(Color.WHITE, flash)
	var ink := Color(0.07, 0.04, 0.1)
	var gold := Color(0.86, 0.64, 0.3)
	if out < 0.08:
		# Lying shut. Look closely: the clasp is an eye, and something peeks out
		_board(Rect2(-45, -5, 90, 5), cover.darkened(0.35))
		draw_polygon(PackedVector2Array([Vector2(-41, -16), Vector2(42, -16), Vector2(42, -5), Vector2(-41, -5)]), PackedColorArray([page.darkened(0.5), page.darkened(0.4), page, page.darkened(0.15)]))
		for i in 7:
			var y := -14.6 + i * 1.5
			draw_line(Vector2(-40, y), Vector2(42 - i % 3, y), Color(0.38, 0.27, 0.2, 0.55), 0.8, true)
		_board(Rect2(-45, -22, 90, 7), cover)
		Paint.ball(self, Vector2(-43, -11), Vector2(6, 11.5), cover)
		for x in [-34.0, 30.0]:
			draw_polygon(PackedVector2Array([Vector2(x, -23), Vector2(x + 12, -23), Vector2(x + 12, -14), Vector2(x, -14)]), PackedColorArray([gold.lightened(0.3), gold, gold.darkened(0.5), gold.darkened(0.35)]))
			for k in 2:
				Paint.ball(self, Vector2(x + 3 + k * 6, -19), Vector2(1.5, 1.5), gold.lightened(0.2))
		for i in 8:
			draw_line(Vector2(-19 + i * 6, -18.5), Vector2(-16 + i * 6, -18.5), Color(gold, 0.65), 1.0, true)
		Paint.ball(self, Vector2(4, -13), Vector2(9.5, 9.5), gold)
		Paint.eye(self, Vector2(4, -13), 6.2, Vector2(sin(time * 0.7), 0.1), Color(0.55, 0.85, 0.25), Color(0.9, 0.88, 0.66))
		var wake := clampf(sin(time * 0.9) * 3.0 - 1.6, 0.0, 1.0)
		var lid := 6.6 * (1.0 - wake * 0.8)
		for side in [-1.0, 1.0]:
			Paint.ball(self, Vector2(4, -13 + side * (7.4 - lid * 0.5)), Vector2(7.4, lid * 0.56), cover.lightened(0.1))
		var peek := maxf(sin(time * 1.3), 0.0) * 13.0
		if peek > 1.0:
			_tentacle(Vector2(40, -10), Vector2(46 + peek * 0.5, -8), Vector2(43 + peek, -13 - peek * 0.4 + sin(time * 5.0) * 2.0), 3.5)
		return
	# Wide open, with the dark between its pages
	draw_polygon(PackedVector2Array([Vector2(-64, 0), Vector2(-57, -9), Vector2(0, -3), Vector2(57, -9), Vector2(64, 0)]), PackedColorArray([cover.darkened(0.4), cover.lightened(0.2), cover.darkened(0.3), cover.lightened(0.2), cover.darkened(0.4)]))
	for side in [-1.0, 1.0]:
		for i in 4:
			# Loose, curling pages on top of each other
			var lift := i * 2.3 + sin(time * 8.0 + i) * 0.8 * out
			var sheet := Paint.bend(Vector2(side * 4, -5 - i), Vector2(side * 27, -15 - lift * 1.6), Vector2(side * (54 - i * 3), -8 - lift), 8)
			sheet.append(Vector2(side * (53 - i * 3), -5 - lift))
			sheet.append(Vector2(side * 4, -3))
			var near_dark := page.darkened(0.5 - i * 0.05)
			var colors := PackedColorArray()
			for k in sheet.size():
				colors.append(near_dark.lerp(page.lightened(0.04 * i), clampf(k / 6.0, 0.0, 1.0)) if k < 10 else near_dark)
			draw_polygon(sheet, colors)
			draw_polyline(sheet.slice(0, 9), Color(0.36, 0.25, 0.2, 0.6), 0.9, true)
	Paint.ball(self, Vector2(0, -9), Vector2(17, 9), ink)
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


## One side of the cover: leather with a lit edge on top.
func _board(box: Rect2, color: Color) -> void:
	draw_polygon(PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]),
		PackedColorArray([color.lightened(0.24), color.lightened(0.14), color.darkened(0.4), color.darkened(0.3)]))
	draw_line(box.position, Vector2(box.end.x, box.position.y), color.lightened(0.42), 1.2, true)


## A wet, bendy arm that gets thinner towards the tip, with suckers along it.
func _tentacle(from: Vector2, over: Vector2, tip: Vector2, thick: float) -> void:
	var skin := Color(0.42, 0.18, 0.44).lerp(Color.WHITE, flash)
	var path := Paint.bend(from, over, tip, 16)
	Paint.tube(self, path, Paint.taper(thick + 2.4, 1.9, 16), Color(0.09, 0.03, 0.12))
	Paint.tube(self, path, Paint.taper(thick + 1.2, 1.0, 16), skin)
	for i in range(1, 15):
		var side := (path[i + 1] - path[i - 1]).normalized().orthogonal()
		if side.y < 0.0:
			side = -side
		var wide := lerpf(thick, 1.0, i / 16.0)
		# Suckers underneath, and spots and shine on top
		var at := path[i] + side * wide * 0.6
		draw_circle(at, wide * 0.36, Color(0.86, 0.62, 0.72))
		draw_circle(at, wide * 0.17, Color(0.34, 0.1, 0.28))
		if i % 3 == 0:
			draw_circle(path[i] - side * wide * 0.25, wide * 0.22, Color(0.2, 0.06, 0.26, 0.6))
		if i % 2:
			draw_circle(path[i] - side * wide * 0.6, wide * 0.16, Color(1, 0.9, 1, 0.6))
