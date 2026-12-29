extends "res://enemies/drip.gd"
## It looks like any old book, until Wick gets close. Then it snaps open and
## hops after him, biting. If he gets away, it closes and pretends again.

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
	var cover := Color(0.62, 0.2, 0.26).lerp(Color.WHITE, flash)
	var page := Color(0.95, 0.88, 0.74).lerp(Color.WHITE, flash)
	var ink := Color(0.13, 0.09, 0.12)
	var gold := Color(1.0, 0.8, 0.4)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-facing, 1.0))
	# The mouth opens towards Wick, so the spine is on the other side
	var bite := open * (0.5 + 0.28 * sin(time * 12.0)) if is_on_floor() else open * 0.95
	var spine := Vector2(24, -17)
	for half in [1.0, -1.0]:
		# The top half swings up. The bottom half only moves a little.
		var turn: float = bite * 1.2 if half > 0.0 else -bite * (0.12 if is_on_floor() else 0.35)
		var at := func(x: float, y: float) -> Vector2: return spine + Vector2(x, y).rotated(turn)
		var box := [Vector2(-52, 0), Vector2(0, 0), Vector2(0, half * -15.0), Vector2(-52, half * -15.0)]
		var pages := PackedVector2Array()
		for corner in [Vector2(-48, 0), Vector2(-2, 0), Vector2(-2, half * -10.0), Vector2(-48, half * -10.0)]:
			pages.append(at.call(corner.x, corner.y))
		var shell := PackedVector2Array()
		for corner: Vector2 in box:
			shell.append(at.call(corner.x, corner.y))
		draw_colored_polygon(shell, cover if half > 0.0 else cover.darkened(0.2))
		draw_colored_polygon(pages, page)
		shell.append(shell[0])
		draw_polyline(shell, ink, 2.5)
		if open > 0.2:
			for i in 5:
				var x := -46.0 + i * 8.0
				draw_colored_polygon(PackedVector2Array([at.call(x, 0.0), at.call(x + 8.0, 0.0), at.call(x + 4.0, half * 9.0 * open)]), Color.WHITE)
		else:
			draw_line(at.call(-46.0, half * -5.0), at.call(-4.0, half * -5.0), Color(0.7, 0.6, 0.5), 1.2)
		if half > 0.0:
			draw_line(at.call(-44.0, -12.5), at.call(-8.0, -12.5), gold, 2.0)
			if open > 0.2:
				draw_circle(at.call(-26.0, -19.0), 6.5, Color.WHITE)
				draw_circle(at.call(-28.5, -18.5), 3.2, ink)
				draw_line(at.call(-36.0, -28.0), at.call(-18.0, -23.0), ink, 3.5)
	if open > 0.5:
		# A long red bookmark for a tongue
		var tongue := PackedVector2Array([spine + Vector2(-10, 0), spine + Vector2(-34, -5 + sin(time * 9.0) * 3.0), spine + Vector2(-56, -3 + sin(time * 9.0 + 1.0) * 5.0)])
		draw_polyline(tongue, Color(0.95, 0.35, 0.42), 6.0)
	draw_set_transform(Vector2.ZERO)
