extends CharacterBody2D
## A little candle that walks around with a lantern and a burning net.
## Beat it, and it gives its flame to Wick: one more flame of health for the
## rest of the game. Each keeper can only be beaten once.
## Close by, it swings the net. From further away, it throws a net of fire.

const Gear := preload("res://player/gear.gd")
const FireNet := preload("res://enemies/fire_net.gd")

@export var health := 8
@export var embers_per_hit := 1
## Wax beads dropped when beaten. The smith takes these as money.
@export var beads := 12
@export var speed := 85.0
@export var sees_from := 430.0
@export var net_reach := 92.0
## Which prize in player/gear.gd it gives. Use a different one for each keeper.
@export_enum("keeper_flame_1", "keeper_flame_2") var gives := "keeper_flame_1"

var dead := false
var facing := -1.0
var awake := false       # the fight starts once Wick has landed on the same ground
var home_x := 0.0
var state := "walk"     # walk, raise, swing, aim, rest
var state_left := 0.0
var throw_wait := 1.5
var knocked := 0.0
var flash := 0.0
var steps := 0.0
var time := 0.0


func _ready() -> void:
	add_to_group("zappable")
	time = position.x
	home_x = position.x
	var player := get_tree().get_first_node_in_group("player")
	if player and player.gear.has(gives):
		queue_free()


func _physics_process(delta: float) -> void:
	if dead:
		return
	velocity.y = minf(velocity.y + 2200.0 * delta, 900.0)
	state_left -= delta
	throw_wait -= delta
	knocked = maxf(knocked - delta, 0.0)
	var player := get_tree().get_first_node_in_group("player")
	if knocked <= 0.0:
		velocity.x = 0.0
	if player and is_on_floor():
		call("_" + state, player)
	if is_on_floor() and velocity.x != 0.0 and not _floor_at(signf(velocity.x)):
		velocity.x = 0.0
	move_and_slide()


func _go(new_state: String, seconds: float) -> void:
	state = new_state
	state_left = seconds


func _walk(player: Node2D) -> void:
	if knocked > 0.0:
		return
	var way: Vector2 = player.global_position - global_position
	if not awake and player.is_on_floor() and absf(way.x) < sees_from and absf(way.y) < 60.0:
		awake = true
	if not awake or absf(way.x) > sees_from or absf(way.y) > 170.0 or player.frozen or player.dead:
		# Nobody around: wander up and down
		if is_on_wall() and get_wall_normal().x * facing < 0.0 or not _floor_at(facing):
			facing = -facing
		if not awake and (position.x - home_x) * facing > 80.0:
			facing = -facing
		velocity.x = facing * speed * 0.55
		return
	facing = signf(way.x) if absf(way.x) > 4.0 else facing
	if absf(way.x) < net_reach:
		_go("raise", 0.5)
	elif absf(way.x) > 170.0 and throw_wait <= 0.0:
		_go("aim", 0.6)
	else:
		velocity.x = facing * speed


## The net goes up. This is the moment to back away, or to hit first.
func _raise(_player: Node2D) -> void:
	if state_left <= 0.0:
		_go("swing", 0.2)
		Sfx.play("swing")


func _swing(player: Node2D) -> void:
	var way: Vector2 = player.global_position - global_position
	if way.x * facing > -14.0 and absf(way.x) < net_reach + 20.0 and way.y > -74.0 and way.y < 40.0:
		player.hurt_from(global_position.x)
	if state_left <= 0.0:
		_go("rest", 0.85)


func _aim(player: Node2D) -> void:
	if state_left > 0.0:
		return
	throw_wait = 2.8
	var net := Node2D.new()
	net.set_script(FireNet)
	net.position = position + Vector2(facing * 14.0, -58)
	# Just fast enough to come down where Wick is standing
	var flight := 0.85
	var way: Vector2 = player.position + Vector2(0, -20) - net.position
	net.velocity = Vector2(clampf(way.x / flight, -560, 560), way.y / flight - 0.5 * net.GRAVITY * flight)
	get_parent().add_child(net)
	Sfx.play("flare")
	_go("rest", 0.7)


func _rest(_player: Node2D) -> void:
	if state_left <= 0.0:
		_go("walk", 0.0)


func take_hit(damage: int, direction: Vector2) -> void:
	if dead:
		return
	health -= damage
	flash = 1.0
	knocked = 0.12
	velocity.x = direction.x * 190.0
	Sfx.play("hit")
	if health <= 0:
		_give_flame()


func _give_flame() -> void:
	dead = true
	collision_layer = 0
	velocity = Vector2.ZERO
	var player := get_tree().get_first_node_in_group("player")
	for item in Gear.ITEMS:
		if item.id == gives:
			player.get_gear(item)
	player.refill()
	Sfx.play("lantern")
	get_tree().call_group("main", "enemy_beaten", self)
	get_tree().call_group("main", "finish", "keeper")
	get_tree().call_group("main", "add_shake", 6.0)
	get_tree().call_group("hud", "show_message", "The candle keeper bows, and gives you its flame!\nYou have one more flame from now on.")
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.8).set_delay(1.4)
	tween.tween_callback(queue_free)


func _floor_at(side: float) -> bool:
	var from := global_position + Vector2(side * 24.0, -8)
	var ray := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 26), 1)
	return not get_world_2d().direct_space_state.intersect_ray(ray).is_empty()


func _process(delta: float) -> void:
	time += delta
	steps += absf(velocity.x) * delta * 0.11
	flash = maxf(flash - delta * 6.0, 0.0)
	queue_redraw()


func _draw() -> void:
	# Drawn facing right, then flipped when it looks left. It bows when beaten.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1))
	var ink := Color(0.1, 0.08, 0.14)
	var wax := Color(0.5, 0.72, 0.76).lerp(Color.WHITE, flash)
	var shade := Color(0.33, 0.5, 0.58).lerp(Color.WHITE, flash)
	var top := -36.0 + sin(time * 3.0) * 1.0 + (7.0 if dead else 0.0)
	var lean := 7.0 if dead else 3.0 if state == "swing" else -3.0 if state in ["raise", "aim"] else 0.0
	for side in [-1.0, 1.0]:
		draw_circle(Vector2(side * 6.0 + sin(steps + side * PI / 2.0) * 5.0, -4.0 - maxf(cos(steps + side * PI / 2.0), 0.0) * 4.0), 4.5, ink)

	# The lantern hangs from its back hand and swings
	var grip := Vector2(-17, top + (2.0 if dead else 9.0))
	var hang := grip + Vector2(sin(time * 3.0) * 3.0 - 5.0, 9)
	draw_line(Vector2(-7, top + 19), grip, shade, 5.0)
	draw_line(grip, hang, ink, 2.0)
	draw_circle(hang + Vector2(0, 9), 18.0, Color(1.0, 0.75, 0.35, 0.13 + 0.04 * sin(time * 8.0)))
	draw_rect(Rect2(hang.x - 6, hang.y + 2, 12, 14), Color(1.0, 0.82, 0.4))
	draw_circle(hang + Vector2(0, 10), 3.0 + sin(time * 12.0) * 0.6, Color(1.0, 0.98, 0.85))
	draw_rect(Rect2(hang.x - 6, hang.y + 2, 12, 14), ink, false, 2.0)
	draw_line(hang + Vector2(-8, 2), hang + Vector2(8, 2), ink, 3.0)
	draw_line(hang + Vector2(-7, 17), hang + Vector2(7, 17), ink, 3.0)

	# A short, stubby body with drips
	var body := PackedVector2Array([Vector2(-10 + lean, top + 2), Vector2(-7 + lean, top - 1), Vector2(8 + lean, top - 1), Vector2(11 + lean, top + 2),
		Vector2(13, -12), Vector2(16, -5), Vector2(-15, -5), Vector2(-12, -12)])
	draw_colored_polygon(body, wax)
	draw_colored_polygon(PackedVector2Array([body[0], body[1], Vector2(-3 + lean, top - 1), Vector2(-6, -5), body[6], body[7]]), shade)
	body.append(body[0])
	draw_polyline(body, ink, 2.0)
	for run in [[-6.0, 10.0], [0.0, 6.0], [8.0, 12.0]]:
		draw_line(Vector2(run[0] + lean, top + 1), Vector2(run[0] + lean * 0.7, top + run[1]), wax.lightened(0.35), 4.0)
		draw_circle(Vector2(run[0] + lean * 0.7, top + run[1]), 2.2, wax.lightened(0.35))
	# A cross little face
	for x in [2.0, 9.0]:
		var eye := Vector2(x + lean * 0.7, top + 16)
		if dead:
			draw_arc(eye, 2.6, 0.2, PI - 0.2, 6, ink, 1.8)
		else:
			draw_circle(eye, 2.5, ink)
			draw_circle(eye + Vector2(0.8, -0.8), 0.9, Color.WHITE)
			draw_line(eye + Vector2(-3.5, -5.5 if x < 5.0 else -3.5), eye + Vector2(3.5, -3.5 if x < 5.0 else -5.5), ink, 1.8)
	# A small green-blue flame, which is gone once Wick has it
	draw_line(Vector2(lean, top), Vector2(lean, top - 5), ink, 2.0)
	if not dead:
		var tip := Vector2(lean + sin(time * 10.0) * 2.0 - velocity.x * facing * 0.03, top - 23.0 - sin(time * 15.0) * 2.0)
		for layer in [[7.0, 1.0, Color(0.2, 0.75, 0.7)], [4.0, 0.62, Color(0.75, 1.0, 0.85)]]:
			var foot := Vector2(lean, top - 5)
			draw_circle(foot, layer[0], layer[2])
			draw_colored_polygon(PackedVector2Array([foot + Vector2(-layer[0], -1), foot.lerp(tip, layer[1]), foot + Vector2(layer[0], -1)]), layer[2])
	_draw_net(top)
	draw_set_transform(Vector2.ZERO)


## A hoop on a pole, with burning mesh. It lifts before a swing or a throw.
func _draw_net(top: float) -> void:
	if dead:
		return
	var angle := -1.15
	if state == "raise":
		angle = lerpf(-1.15, -2.3, clampf(1.0 - state_left / 0.4, 0.0, 1.0))
	elif state == "aim":
		angle = -2.0 + sin(time * 22.0) * 0.12
	elif state == "swing":
		angle = lerpf(-2.1, 0.45, clampf(1.0 - state_left / 0.2, 0.0, 1.0))
	elif state == "rest":
		angle = 0.45
	var hand := Vector2(13, top + 20)
	var along := Vector2.from_angle(angle)
	var hoop := hand + along * 58.0
	draw_line(Vector2(7, top + 19), hand, Color(0.5, 0.72, 0.76), 5.0)
	draw_line(hand - along * 8.0, hand + along * 42.0, Color(0.5, 0.34, 0.24), 4.0)
	if state == "rest" and throw_wait > 2.0:
		return  # it has just thrown the net
	var hot := 1.0 if state in ["raise", "aim", "swing"] else 0.55
	if state == "swing":
		draw_arc(hand, 66.0, -2.1, angle, 14, Color(1.0, 0.6, 0.2, 0.45), 26.0)
	draw_circle(hoop, 25.0, Color(1.0, 0.45, 0.1, 0.12 + hot * 0.12))
	FireNet.draw_net(self, hoop, 17.0, time, hot)
