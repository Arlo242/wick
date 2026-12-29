extends "res://enemies/drip.gd"
## It looks like any old book, until Wick gets close. Then it snaps open and
## hops after him, biting. If he gets away, it closes and pretends again.

const Paint := preload("res://enemies/paint.gd")

@export var wakes_from := 185.0
@export var forgets_from := 560.0
@export var hop_speed := 460.0

var harmless := true     # closed, so touching it is safe
var hop_wait := 0.0
var open := 0.0          # 0 = closed, 1 = wide open


func _physics_process(delta: float) -> void:
	velocity.y = minf(velocity.y + 2200.0 * delta, 900.0)
	knocked_left = maxf(knocked_left - delta, 0.0)
	hop_wait -= delta
	var player := get_tree().get_first_node_in_group("player")
	if dead or player == null:
		velocity.x = 0.0
		move_and_slide()
		return
	var gap: Vector2 = player.global_position - global_position
	if harmless:
		velocity.x = move_toward(velocity.x, 0.0, 1400.0 * delta)
		if absf(gap.x) < wakes_from and absf(gap.y) < 150.0 and not player.frozen:
			_wake()
	elif is_on_floor():
		if knocked_left <= 0.0:
			velocity.x = move_toward(velocity.x, 0.0, 2600.0 * delta)
		if gap.length() > forgets_from or player.dead:
			harmless = true
			Sfx.play("clink")
		elif hop_wait <= 0.0:
			facing = signf(gap.x) if gap.x != 0.0 else facing
			hop_wait = 0.95
			if _floor_at(facing * 3.0):
				velocity = Vector2(facing * speed, -hop_speed)
				Sfx.play("paper")
	move_and_slide()


func _wake() -> void:
	harmless = false
	hop_wait = 0.4  # a moment to jump back
	Sfx.play("thud")


func take_hit(damage: int, direction: Vector2) -> void:
	if harmless and not dead:
		_wake()
	super(damage, direction)


func _process(delta: float) -> void:
	super(delta)
	open = move_toward(open, 0.0 if harmless else 1.0, delta * 7.0)


func _draw() -> void:
	var cover := Color(0.45, 0.13, 0.15).lerp(Color.WHITE, flash)
	var page := Color(0.88, 0.78, 0.6).lerp(Color.WHITE, flash)
	var gold := Color(0.86, 0.64, 0.3)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-facing, 1.0))
	# The mouth opens towards Wick, so the spine is on the other side
	var bite := open * (0.5 + 0.28 * sin(time * 12.0)) if is_on_floor() else open * 0.95
	var spine := Vector2(24, -17)
	if open > 0.2:
		# A wet, dark throat
		draw_colored_polygon(PackedVector2Array([spine + Vector2(1, 0), spine + Vector2(-36, 0).rotated(bite * 1.1), spine + Vector2(-42, 0), spine + Vector2(-36, 0).rotated(-bite * 0.12)]), Color(0.2, 0.03, 0.06))
	for half in [1.0, -1.0]:
		# The top half swings up. The bottom half only moves a little.
		var turn: float = bite * 1.2 if half > 0.0 else -bite * (0.12 if is_on_floor() else 0.35)
		var place := Transform2D(turn, spine)
		var out: float = -half   # the way from the pages to the cover
		# Yellow pages, a little uneven
		var inside := page.lightened(0.1)
		var deep := page.darkened(0.45)
		draw_polygon(place * PackedVector2Array([Vector2(-48, 0), Vector2(-2, 0), Vector2(-2, out * 10), Vector2(-48, out * 10)]), PackedColorArray([inside, deep, deep, page.darkened(0.15)]))
		for i in 5:
			var y := out * (1.2 + i * 1.9)
			draw_line(place * Vector2(-48 + i % 2 * 1.5, y), place * Vector2(-3, y), Color(0.42, 0.3, 0.2, 0.55), 0.9, true)
		# Worn leather with a raised edge, stitches and gold corners
		var lit := cover.lightened(0.16) if half > 0.0 else cover.darkened(0.25)
		var dim := cover.darkened(0.3) if half > 0.0 else cover.darkened(0.55)
		draw_polygon(place * PackedVector2Array([Vector2(-53, out * 9.5), Vector2(1, out * 9.5), Vector2(3, out * 15.5), Vector2(-53, out * 15.5)]), PackedColorArray([dim, dim, lit, lit]))
		draw_line(place * Vector2(-53, out * 15.5), place * Vector2(2, out * 15.5), cover.lightened(0.4) if half > 0.0 else cover.darkened(0.6), 1.4, true)
		for i in 9:
			draw_line(place * Vector2(-46 + i * 5, out * 12.5), place * Vector2(-43.5 + i * 5, out * 12.5), Color(gold, 0.8), 1.1, true)
		draw_polygon(place * PackedVector2Array([Vector2(-54, out * 8.5), Vector2(-45, out * 8.5), Vector2(-48, out * 16.5), Vector2(-54, out * 16.5)]), PackedColorArray([gold.darkened(0.4), gold.darkened(0.2), gold.lightened(0.3), gold]))
		if open > 0.2:
			# Crooked yellow teeth growing out of the paper
			for i in 7:
				var x := -46.0 + i * 5.8
				var long := (12.0 - i * 0.9 - i % 2 * 2.5) * open
				Paint.spike(self, place * Vector2(x, out * 1.5), place * Vector2(x + 1.5, -out * long), 2.4, Color(0.95, 0.88, 0.7), 0.1 * out)
	# Raised bands on a round spine
	Paint.ball(self, spine + Vector2(1, 0), Vector2(6.5, 16.5), cover.darkened(0.1))
	for y in [-9.0, 0.0, 9.0]:
		draw_line(spine + Vector2(-4.5, y), spine + Vector2(7, y), Color(gold, 0.85), 1.6, true)
	if open > 0.2:
		# An eye bulges out of the cover, under a heavy lid
		var lid := Transform2D(bite * 1.2, spine)
		var at := lid * Vector2(-26, -18.5)
		Paint.eye(self, at, 6.8, Vector2(-0.9, 0.35), Color(0.9, 0.65, 0.1), Color(0.95, 0.88, 0.74))
		draw_line(at + Vector2(-4, -3), at + Vector2(-6, -1), Color(0.8, 0.15, 0.1, 0.6), 0.8, true)
		Paint.tube(self, Paint.bend(lid * Vector2(-36, -21), lid * Vector2(-27, -30), lid * Vector2(-17, -20), 6), [1.0, 2.6, 3.4, 3.6, 3.2, 2.4, 1.0], cover)
	if open > 0.5:
		# A long red bookmark for a tongue, wet and curling
		var wave := sin(time * 9.0) * 4.0
		Paint.tube(self, Paint.bend(spine + Vector2(-8, 1), spine + Vector2(-34, -6 + wave), spine + Vector2(-58, 2 - wave), 9), [4.0, 5.0, 5.2, 5.0, 4.8, 4.4, 4.0, 3.4, 2.6, 1.2], Color(0.72, 0.13, 0.2))
	draw_set_transform(Vector2.ZERO)
