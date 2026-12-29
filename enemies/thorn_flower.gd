extends StaticBody2D
## A flower rooted to one spot that spits thorny seeds at Wick. It opens wide
## just before it spits. Swing at a seed to bat it back for double damage.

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
	var green := Color(0.32, 0.55, 0.34)
	var petal := Color(0.82, 0.32, 0.6).lerp(Color.WHITE, flash)
	var head := Vector2(facing * (6.0 - open * 8.0) + sin(time * 1.7) * 3.0, -46 + sin(time * 2.3) * 2.0)
	# Leaves and a thorny stem
	for side in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(side * 18, -14), Vector2(side * 36, -6), Vector2(side * 16, 1)]), green)
		draw_line(Vector2(side * 4, -2), Vector2(side * 30, -7), green.lightened(0.25), 2.0)
	draw_polyline(PackedVector2Array([Vector2(0, 0), Vector2(-facing * 6.0, -20), head]), green.darkened(0.15), 7.0)
	for i in 3:
		draw_line(Vector2(-facing * 4.0, -8.0 - i * 9), Vector2(-facing * 13.0, -12.0 - i * 9), green.lightened(0.2), 2.5)
	# Petals spread when it is about to spit
	for i in 9:
		var way := Vector2.from_angle(i * TAU / 9.0 + time * 0.2)
		var long := 25.0 + open * 7.0
		var side := way.orthogonal() * 8.0
		draw_colored_polygon(PackedVector2Array([head + way * 8.0 + side * 0.5, head + way * long * 0.7 + side, head + way * long, head + way * long * 0.7 - side, head + way * 8.0 - side * 0.5]), petal if i % 2 else petal.darkened(0.18))
	draw_circle(head, 15.0, Color(0.97, 0.78, 0.35).lerp(Color.WHITE, flash))
	draw_circle(head + Vector2(facing * 5.0, 4), 3.0 + open * 6.0, Color(0.25, 0.08, 0.2))
	for side in [-1.0, 1.0]:
		var eye := head + Vector2(facing * 4.0 + side * 6.0, -5)
		draw_circle(eye, 2.6, Color(0.2, 0.08, 0.16))
		draw_line(eye + Vector2(-side * 3.0, -2.5), eye + Vector2(side * 4.0, -6.0), Color(0.2, 0.08, 0.16), 2.0)
