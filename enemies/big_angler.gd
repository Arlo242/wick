extends "res://enemies/anglerfish.gd"
## Old Gulper, the boss of the drowned city: a giant anglerfish. It lunges
## across the water and spits rings of bubbles. Below half health its light
## turns red, it lunges twice in a row, and calls puffers to help.
## Running into a wall leaves it dizzy. Hit it then!

const Spike := preload("res://enemies/spike.gd")
const Puffer := preload("res://enemies/puffer.tscn")

@export var boss_name := "Old Gulper"
@export var wakes_from := 780.0

var max_health := 40
var awake := false
var lunges_left := 0
var last_attack := ""
var helpers: Array = []


func _ready() -> void:
	super()
	water = water.grow(-40.0)
	max_health = health
	var main := get_tree().get_first_node_in_group("main")
	if main and main.is_finished("boss"):
		queue_free()


func _act(wick: Vector2, player: Node2D, delta: float) -> void:
	if not awake:
		velocity = Vector2(0, sin(time * 1.6) * 12.0)
		if player.swimming() and global_position.distance_to(wick) < wakes_from and not player.frozen:
			awake = true
			get_tree().call_group("gates", "close_up")
			get_tree().call_group("hud", "show_title", boss_name)
			Music.play("boss")
			Sfx.play("roar")
			get_tree().call_group("main", "add_shake", 9.0)
			_show_health()
			_change("chase", 1.6)
		return
	var wish := Vector2.ZERO
	match state:
		"chase":
			_look_at(wick)
			if global_position.distance_to(wick) > 230.0:
				wish = way * speed * (1.4 if _angry() else 1.0)
			if state_left <= 0.0:
				_choose(wick)
		"open":
			if state_left > 0.12:
				_look_at(wick)
			if state_left <= 0.0:
				_lunge(0.8)
		"lunge":
			velocity = way * lunge_speed
			var hit_wall := is_on_wall() or is_on_floor() or is_on_ceiling() or position.x <= water.position.x + 2.0 or position.x >= water.end.x - 2.0
			if hit_wall and state_left < 0.7:
				Sfx.play("thud")
				get_tree().call_group("main", "add_shake", 11.0)
				lunges_left = 0
				velocity = -way * 120.0
				_change("dizzy", 1.9)
			elif state_left <= 0.0 and lunges_left > 0:
				lunges_left -= 1
				_open(wick, 0.55)
			elif state_left <= 0.0:
				_change("tired", 1.3)
			return
		"breathe_in":
			_look_at(wick)
			if state_left <= 0.0:
				_spit()
				_change("tired", 1.2)
		"tired", "dizzy":
			wish = Vector2(0, sin(time * 5.0) * 20.0)
			if state_left <= 0.0:
				_change("chase", 0.5 if _angry() else 0.9)
	velocity = velocity.move_toward(wish, 800.0 * delta)


func _choose(wick: Vector2) -> void:
	helpers = helpers.filter(func(fish: Variant) -> bool: return is_instance_valid(fish) and not fish.dead)
	var choices := ["lunge", "spit"]
	if _angry() and helpers.size() < 1:
		choices.append("call")
	choices.erase(last_attack)
	if last_attack == "spit":
		choices = ["lunge"]
	last_attack = choices.pick_random()
	match last_attack:
		"lunge":
			lunges_left = 1 if _angry() else 0
			_open(wick, 0.6)
		"spit":
			_change("breathe_in", 0.65)
			Sfx.play("breath")
		"call":
			Sfx.play("roar")
			get_tree().call_group("main", "add_shake", 6.0)
			var fish := Puffer.instantiate()
			fish.position = Vector2(water.get_center().x, water.end.y - 20.0)
			fish.beads = 0
			helpers.append(fish)
			get_parent().add_child(fish)
			_change("tired", 0.8)


func _spit() -> void:
	Sfx.play("splash")
	var count := 10 if _angry() else 7
	for i in count:
		var spike := Node2D.new()
		spike.set_script(Spike)
		spike.bubble = true
		spike.time_left = 1.9
		var out := way.rotated((i - (count - 1) / 2.0) * 0.45)
		spike.position = position + out * 60.0
		spike.velocity = out * 270.0
		get_parent().add_child(spike)


func take_hit(damage: int, direction: Vector2) -> void:
	if dead or not awake:
		return
	health -= damage
	flash = 1.0
	seen = 1.0
	Sfx.play("hit")
	$Splash.restart()
	_show_health()
	if health <= 0:
		_beaten()
	elif state in ["chase", "tired", "dizzy"]:
		velocity = direction * 110.0


func _beaten() -> void:
	dead = true
	collision_layer = 0
	Sfx.play("splat")
	Sfx.play("roar")
	get_tree().call_group("main", "enemy_beaten", self)
	get_tree().call_group("main", "add_shake", 14.0)
	Music.play(get_parent().theme)
	get_tree().call_group("main", "finish", "boss")
	for fish: Variant in helpers:
		if is_instance_valid(fish) and not fish.dead:
			fish.take_hit(99, Vector2.ZERO)
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "rotation", PI * facing, 1.6)
	tween.tween_property(self, "position:y", position.y - 90.0, 1.6)
	tween.tween_property(self, "modulate:a", 0.0, 0.8).set_delay(1.0)
	tween.chain().tween_callback(queue_free)


func _show_health() -> void:
	get_tree().call_group("hud", "show_boss", boss_name, maxf(float(health) / max_health, 0.0))


func _angry() -> bool:
	return awake and health <= max_health * 0.5


func _process(delta: float) -> void:
	super(delta)
	if awake and not dead:
		seen = maxf(seen, 0.85)
	if state == "breathe_in":
		jaw = 0.8
