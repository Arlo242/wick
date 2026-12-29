extends StaticBody2D
## A flower rooted to one spot that spits thorny seeds at Wick. It opens wide
## just before it spits. Swing at a seed to bat it back for double damage.

const Paint := preload("res://enemies/paint.gd")

@export var health := 3
@export var embers_per_hit := 1
## Wax beads dropped when beaten. The smith takes these as money.
@export var beads := 4
@export var seconds_between_seeds := 2.4
@export var seed_speed := 330.0
@export var sees_from := 640.0

const Seed := preload("res://enemies/seed.gd")

var dead := false
var wait := 1.2
var open := 0.0     # how wide the mouth is, from 0 to 1
var flash := 0.0
var time := 0.0
var facing := -1.0


func _ready() -> void:
	add_to_group("zappable")
	add_to_group("thorn_flowers")
	time = position.x


func _physics_process(delta: float) -> void:
	if dead:
		return
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var way: Vector2 = player.global_position - global_position
	facing = signf(way.x) if absf(way.x) > 6.0 else facing
	if way.length() > sees_from or player.frozen:
		wait = maxf(wait, 0.9)
		return
	wait -= delta
	if wait <= 0.0:
		wait = seconds_between_seeds
		_spit(player)


func _spit(player: Node2D) -> void:
	var from := position + Vector2(facing * 26.0, -46)
	var thorn := Area2D.new()
	thorn.set_script(Seed)
	thorn.position = from
	thorn.velocity = (player.position + Vector2(0, -25) - from).normalized() * seed_speed
	get_parent().add_child(thorn)
	Sfx.play("swing")


func take_hit(damage: int, _direction: Vector2) -> void:
	if dead:
		return
	health -= damage
	flash = 1.0
	Sfx.play("hit")
	if health <= 0:
		dead = true
		get_tree().call_group("main", "enemy_beaten", self)
		collision_layer = 0
		Sfx.play("splat")
		var tween := create_tween()
		tween.tween_property(self, "scale", Vector2(1.4, 0.1), 0.25)
		tween.tween_property(self, "modulate:a", 0.0, 0.35)
		tween.tween_callback(queue_free)


func _process(delta: float) -> void:
	time += delta
	flash = maxf(flash - delta * 6.0, 0.0)
	open = move_toward(open, 1.0 if wait < 0.55 else 0.0, delta * 5.0)
	queue_redraw()


func _draw() -> void:
	var green := Color(0.27, 0.45, 0.24)
	var petal := Color(0.76, 0.22, 0.46).lerp(Color.WHITE, flash)
	var head := Vector2(facing * (6.0 - open * 8.0) + sin(time * 1.7) * 3.0, -46 + sin(time * 2.3) * 2.0)
	# Broad leaves with veins
	for side in [-1.0, 1.0]:
		for leaf in [[38.0, -5.0, 0.2], [27.0, -21.0, 0.0]]:
			var tip := Vector2(side * leaf[0], leaf[1])
			var shape := Paint.bend(Vector2.ZERO, tip * 0.5 + Vector2(0, -13), tip, 7)
			var under := Paint.bend(tip, tip * 0.5 + Vector2(0, 5), Vector2.ZERO, 7)
			shape.append_array(under.slice(1, 7))
			var color := green.darkened(float(leaf[2]))
			Paint.fill(self, shape, tip * 0.48 + Vector2(0, -2), func(spot: Vector2) -> Color: return color.lightened(0.16 - spot.y * 0.22).darkened(spot.length() * 0.22))
			draw_line(Vector2.ZERO, tip * 0.94, color.lightened(0.35), 1.4, true)
			for i in range(1, 5):
				var at := tip * (0.16 * i)
				draw_line(at, at + Vector2(side * 5, -4), Color(color.lightened(0.3), 0.7), 1.0, true)
				draw_line(at, at + Vector2(side * 5, 2.5), Color(color.lightened(0.3), 0.5), 1.0, true)
	# A bent stem full of thorns
	var stem := Paint.bend(Vector2(0, 0), Vector2(-facing * 13.0, -24), head, 10)
	for i in range(1, 9):
		var way := (stem[i + 1] - stem[i - 1]).normalized().orthogonal() * (1.0 if i % 2 else -1.0)
		Paint.spike(self, stem[i], stem[i] + way * 11.0 + Vector2(0, -3), 2.4, Color(0.6, 0.4, 0.28))
	Paint.tube(self, stem, Paint.taper(5.2, 3.8, 10), green.darkened(0.08))
	# Two rings of petals. They spread when it is about to spit
	for ring in 2:
		for i in 9:
			var way := Vector2.from_angle((i + ring * 0.5) * TAU / 9.0 + sin(time * 0.8) * 0.08)
			var long := (29.0 if ring == 0 else 22.0) + open * 7.0
			var side := way.orthogonal() * (7.4 if ring == 0 else 5.8)
			var shape := PackedVector2Array([head + way * 7.0 + side * 0.4, head + way * long * 0.5 + side * 0.95, head + way * long * 0.8 + side * 0.85, head + way * long * 0.97 + side * 0.25,
				head + way * long * 0.92, head + way * long * 0.97 - side * 0.25, head + way * long * 0.8 - side * 0.85, head + way * long * 0.5 - side * 0.95, head + way * 7.0 - side * 0.4])
			var color := petal.darkened(0.3 if ring == 0 else 0.06)
			Paint.fill(self, shape, head + way * long * 0.55, func(spot: Vector2) -> Color:
				return color.lightened(maxf(spot.dot(way), 0.0) * 0.32).darkened(maxf(-spot.dot(way), 0.0) * 0.45 + maxf(way.y, 0.0) * 0.15))
			for vein in [-0.45, 0.0, 0.45]:
				draw_line(head + way * 9.0, head + way * long * 0.82 + side * vein, Color(petal.darkened(0.55), 0.4), 0.9, true)
	# A heart packed with tiny seeds, around a mouth with hooked teeth
	Paint.ball(self, head, Vector2(14.5, 14.5), Color(0.62, 0.4, 0.14).lerp(Color.WHITE, flash))
	for i in 54:
		var out := sqrt(i / 54.0) * 13.5
		var at := head + Vector2.from_angle(i * 2.39996) * out
		draw_circle(at, 1.25, Color(0.98, 0.78, 0.32) if out > 8.0 else Color(0.5, 0.27, 0.1))
	var mouth := head + Vector2(facing * 4.0, 2)
	var gape := 4.5 + open * 7.0
	Paint.ball(self, mouth, Vector2(gape + 1.8, gape + 1.8), Color(0.52, 0.12, 0.2))
	draw_circle(mouth, gape, Color(0.1, 0.02, 0.05))
	for i in 9:
		var way := Vector2.from_angle(TAU * i / 9.0 + 0.2)
		Paint.spike(self, mouth + way * (gape + 0.8), mouth + way * gape * 0.42, 1.7, Color(0.96, 0.92, 0.78))
