extends CharacterBody2D
## A bouncy jellyfish that hangs over water. Hold down and swing to bounce
## off its top. It can't be beaten, so it is always there to bounce on,
## but it stings if you touch it.

## How far it bobs up and down.
@export var bob := 8.0

var dead := false   # never true, but Wick checks this before getting hurt
var home := Vector2.ZERO
var time := 0.0
var squash := 0.0
var flash := 0.0


func _ready() -> void:
	home = position
	time = position.x * 0.01


func _physics_process(delta: float) -> void:
	time += delta
	# Pulled back home like a spring
	var target := home + Vector2(0, sin(time * 2.0) * bob)
	velocity += (target - position) * 60.0 * delta
	velocity *= exp(-5.0 * delta)
	move_and_slide()


func take_hit(_damage: int, direction: Vector2) -> void:
	velocity += direction * 260.0
	squash = 1.0
	flash = 1.0
	Sfx.play("boing")


func _process(delta: float) -> void:
	squash = move_toward(squash, 0.0, delta * 3.0)
	flash = maxf(flash - delta * 5.0, 0.0)
	queue_redraw()


func _draw() -> void:
	var wobble := sin(squash * 14.0) * squash
	var wide := 36.0 + wobble * 9.0 + sin(time * 3.0) * 1.5
	var tall := 32.0 - wobble * 9.0 - sin(time * 3.0) * 1.5
	# Trailing arms
	for i in 5:
		var arm := PackedVector2Array()
		for step in 8:
			var down := step * 8.0
			arm.append(Vector2((i - 2) * 12.0 + sin(time * 3.0 + step * 0.7 + i) * step * 1.1, 6.0 + down))
		draw_polyline(arm, Color(0.95, 0.5, 0.75, 0.7), 4.0 if i % 2 == 0 else 2.5)
	# Bell, with a frilly edge
	var bell := PackedVector2Array()
	for i in 25:
		var a := PI + PI * i / 24.0
		bell.append(Vector2(cos(a) * wide, 8.0 + sin(a) * tall))
	draw_colored_polygon(bell, Color(0.85, 0.36, 0.66).lerp(Color.WHITE, flash))
	# Things glowing inside, and lines down the bell
	for i in 5:
		var rib := (i - 2) * wide * 0.36
		draw_line(Vector2(rib * 0.35, 8.0 - tall * 0.9), Vector2(rib, 6), Color(1.0, 0.6, 0.82, 0.55), 1.8)
	for i in 4:
		draw_circle(Vector2((i - 1.5) * 13.0, -12.0 - (i % 2) * 5.0), 3.2, Color(1.0, 0.82, 0.92, 0.55 + 0.3 * sin(time * 3.0 + i)))
	for i in 7:
		draw_circle(Vector2(lerpf(-wide + 5.0, wide - 5.0, i / 6.0), 8.0), 5.5, Color(0.98, 0.62, 0.8))
	draw_polyline(bell, Color(1.0, 0.75, 0.88), 2.5)
	draw_arc(Vector2(0, 8), tall * 0.72, PI + 0.5, PI + 1.3, 8, Color(1.0, 0.88, 0.95), 4.0)
	for x in [-9.0, 9.0]:
		draw_circle(Vector2(x, -4), 3.0, Color(0.25, 0.06, 0.2))
	draw_arc(Vector2(0, -2), 4.0, 0.3, PI - 0.3, 8, Color(0.25, 0.06, 0.2), 2.0)
