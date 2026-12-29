extends CharacterBody2D
## Moths love flames. This one flutters in place until Wick comes close,
## then drifts after him. It flies through walls.

@export var health := 2
@export var embers_per_hit := 1
## Wax beads dropped when beaten. The smith takes these as money.
@export var beads := 2
@export var speed := 150.0
## How close Wick must be before the moth notices.
@export var sees_from := 400.0
## How far a hit throws it back. Big moths are hard to push.
@export var thrown_back := 420.0
## A purple orb that circles the moth and hurts. When Wick is above the moth it
## rushes to the top, so nobody can keep bouncing there.
@export var orb := false

var dead := false
var flash := 0.0
var time := 0.0
var orb_angle := 0.0
var home := Vector2.ZERO


func _ready() -> void:
	add_to_group("zappable")
	home = position
	time = position.x


func _physics_process(delta: float) -> void:
	if dead:
		return
	var player := get_tree().get_first_node_in_group("player")
	var target := home
	if player and not player.dead and global_position.distance_to(player.global_position) < sees_from:
		target = player.global_position + Vector2(0, -34)
	var wish := Vector2.ZERO
	if global_position.distance_to(target) > 12.0:
		wish = global_position.direction_to(target) * speed
	wish.y += sin(time * 5.0) * 60.0
	velocity = velocity.move_toward(wish, 420.0 * delta)
	move_and_slide()
	if orb and player:
		_move_orb(delta, player)


func _move_orb(delta: float, player: Node2D) -> void:
	var wick := player.global_position + Vector2(0, -25)
	var way := wick - global_position
	if way.y < -30.0 and absf(way.x) < 130.0 and way.length() < 260.0:
		orb_angle = rotate_toward(orb_angle, way.angle(), 5.5 * delta)
	else:
		orb_angle += 2.2 * delta
	if not player.dead and wick.distance_to(to_global(_orb_spot())) < 36.0:
		player.hurt_from(to_global(_orb_spot()).x)


func _orb_spot() -> Vector2:
	return Vector2.from_angle(orb_angle) * 42.0


func _process(delta: float) -> void:
	time += delta
	flash = maxf(flash - delta * 6.0, 0.0)
	queue_redraw()


func take_hit(damage: int, direction: Vector2) -> void:
	if dead:
		return
	health -= damage
	flash = 1.0
	velocity = direction * thrown_back
	Sfx.play("hit")
	if health <= 0:
		dead = true
		get_tree().call_group("main", "enemy_beaten", self)
		collision_layer = 0
		Sfx.play("splat")
		var tween := create_tween().set_parallel()
		tween.tween_property(self, "position:y", position.y + 90.0, 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tween.tween_property(self, "rotation", 3.0, 0.5)
		tween.tween_property(self, "modulate:a", 0.0, 0.5)
		tween.chain().tween_callback(queue_free)


func _draw() -> void:
	if orb and not dead:
		for i in 6:
			var behind := Vector2.from_angle(orb_angle - (6 - i) * 0.13) * 42.0
			draw_circle(behind, 2.0 + i * 0.6, Color(0.6, 0.25, 1.0, 0.08 + i * 0.05))
		draw_circle(_orb_spot(), 11.0 + sin(time * 6.0), Color(0.6, 0.25, 1.0, 0.3))
		draw_circle(_orb_spot(), 7.5, Color(0.55, 0.2, 0.95))
		draw_circle(_orb_spot(), 4.5, Color(0.78, 0.5, 1.0))
		draw_circle(_orb_spot() + Vector2(-1.5, -2), 1.8, Color(1, 0.92, 1))
	var flap := sin(time * 20.0) * 0.45 + 0.65
	var wing := Color(0.62, 0.56, 0.74).lerp(Color.WHITE, flash)
	var edge := Color(0.86, 0.8, 0.95)
	for side in [-1.0, 1.0]:
		var top := PackedVector2Array([Vector2(side * 4, -4), Vector2(side * 22, -22 * flap - 8),
			Vector2(side * 36, -14 * flap - 2), Vector2(side * 26, 4), Vector2(side * 4, 4)])
		var low := PackedVector2Array([Vector2(side * 4, 2), Vector2(side * 24, 6),
			Vector2(side * 20, 20 * flap + 4), Vector2(side * 4, 10)])
		draw_colored_polygon(low, wing.darkened(0.2))
		draw_colored_polygon(top, wing)
		draw_polyline(top, edge, 1.5)
		# Veins, eye spots and a dusty edge
		for i in 3:
			draw_line(Vector2(side * 5, -1), top[1 + i].lerp(Vector2(side * 5, 0), 0.12), wing.darkened(0.25), 1.2)
		draw_line(Vector2(side * 5, 4), low[2].lerp(Vector2(side * 5, 4), 0.15), wing.darkened(0.4), 1.2)
		draw_polyline(low, edge.darkened(0.25), 1.2)
		for i in 4:
			draw_circle(top[1].lerp(top[2], i / 3.0).lerp(Vector2.ZERO, 0.1), 1.4, edge)
		draw_circle(Vector2(side * 22, -8 * flap - 3), 5.2, Color(0.3, 0.2, 0.34))
		draw_circle(Vector2(side * 22, -8 * flap - 3), 4.0, Color(0.95, 0.65, 0.35))
		draw_circle(Vector2(side * 22, -8 * flap - 3), 1.8, Color(0.2, 0.1, 0.2))
		draw_circle(Vector2(side * 16, 9 * flap + 2), 2.6, Color(0.95, 0.65, 0.35, 0.8))
		draw_line(Vector2(side * 2, -12), Vector2(side * 10, -24), edge, 1.5)
		for i in 4:
			var stalk := Vector2(side * 2, -12).lerp(Vector2(side * 10, -24), 0.4 + i * 0.2)
			draw_line(stalk, stalk + Vector2(side * 5, 1), edge, 1.0)
	draw_circle(Vector2(0, -8), 7.0, Color(0.35, 0.3, 0.45).lerp(Color.WHITE, flash))
	draw_line(Vector2(0, -4), Vector2(0, 13), Color(0.35, 0.3, 0.45).lerp(Color.WHITE, flash), 9.0)
	for x in [-3.0, 3.0]:
		draw_circle(Vector2(x, -9), 2.2, Color(1.0, 0.85, 0.5))
	# A fluffy collar and a striped tail
	for i in 5:
		draw_circle(Vector2((i - 2) * 3.4, -2.0 + absf(i - 2) * -0.8), 3.0, Color(0.88, 0.82, 0.92).lerp(Color.WHITE, flash))
	for i in 3:
		draw_line(Vector2(-4, 4 + i * 4), Vector2(4, 4 + i * 4), Color(0.62, 0.5, 0.6), 1.5)
