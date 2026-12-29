extends Node2D
## An arrow from the Thread Bow, a quill, an Ember Bomb, or the Hairpin Boomerang. It can hit
## anything a swing can hit, and stops at walls.

const GearArt := preload("res://player/gear_art.gd")
const ARROW_SPEED := 900.0
const PIN_SPEED := 760.0
const BOMB_REACH := 80.0
const PIN_SLOWS := 1500.0   # how hard the boomerang is pulled back

var kind := "bow"
var direction := Vector2.RIGHT
var player: CharacterBody2D
var velocity := Vector2.ZERO
var coming_back := false
var stuck := 0.0            # an arrow stays in the wall for a moment
var earns := true           # hits with it give embers
var age := 0.0
var blast := 0.0            # how much longer a bomb's blast can be seen
var already_hit: Array = []


func _ready() -> void:
	z_index = 6
	velocity = direction * (PIN_SPEED if kind == "hairpin" else ARROW_SPEED)
	if kind == "bomb":
		velocity = direction * 520.0 + Vector2(0, -260.0 if direction.y == 0.0 else 0.0)


func _physics_process(delta: float) -> void:
	age += delta
	if blast > 0.0:
		blast -= delta
		if blast <= 0.0:
			queue_free()
		return
	if stuck > 0.0:
		stuck -= delta
		modulate.a = minf(stuck * 3.0, 1.0)
		if stuck <= 0.0:
			queue_free()
		return
	if age > (0.4 if kind == "quill" else 3.0):
		queue_free()
		return
	if kind == "hairpin":
		_turn_back(delta)
		if is_queued_for_deletion():
			return
	else:
		var pull: float = {"quill": 0.0, "bomb": 1200.0}.get(kind, 260.0)
		velocity.y += pull * delta  # arrows drop a little, bombs a lot
	var step := velocity * delta
	if not coming_back:
		var ray := PhysicsRayQueryParameters2D.create(position, position + step + step.normalized() * 8.0, 1)
		var wall := get_world_2d().direct_space_state.intersect_ray(ray)
		if not wall.is_empty():
			_hit_things()
			if kind == "bomb":
				_blow_up()
				return
			if kind == "hairpin":
				_come_back()
			else:
				stuck = 0.6
			Sfx.play("clink")
			return
	position += step
	_hit_things()


func _turn_back(delta: float) -> void:
	if not coming_back:
		velocity = velocity.move_toward(Vector2.ZERO, PIN_SLOWS * delta)
		if velocity.length() < 60.0:
			_come_back()
		return
	var home := player.position + Vector2(0, -28)
	velocity = velocity.move_toward(position.direction_to(home) * PIN_SPEED, PIN_SLOWS * 2.5 * delta)
	if position.distance_to(home) < 30.0:
		Sfx.play("talk")
		queue_free()


func _come_back() -> void:
	coming_back = true
	velocity = Vector2.ZERO
	already_hit.clear()  # so it can hit again on the way back


## A bomb hurts everything near it. Only the first one gives an ember.
func _blow_up() -> void:
	if blast > 0.0:
		return
	blast = 0.3
	Sfx.play("flare")
	get_tree().call_group("main", "add_shake", 5.0)
	_hit_things()


func _hit_things() -> void:
	var circle := CircleShape2D.new()
	circle.radius = BOMB_REACH if blast > 0.0 else 20.0 if kind == "hairpin" else 12.0
	var search := PhysicsShapeQueryParameters2D.new()
	search.shape = circle
	search.transform = Transform2D(0.0, position)
	search.collision_mask = 4  # the "enemies" layer
	search.collide_with_areas = true
	for found in get_world_2d().direct_space_state.intersect_shape(search):
		var target: Node = found.collider
		if target in already_hit or not target.has_method("take_hit"):
			continue
		if kind == "bomb" and blast <= 0.0:
			_blow_up()
			return
		already_hit.append(target)
		player.strike(target, velocity.normalized() if velocity.length() > 1.0 else direction, earns)
		if kind == "bomb":
			earns = false
		elif kind != "hairpin":
			queue_free()
			return


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if kind == "hairpin":
		GearArt.draw_hairpin(self, Vector2.ZERO, age * 22.0)
	elif kind == "bomb" and blast > 0.0:
		var big := BOMB_REACH * (1.0 - blast * blast * 6.0)
		draw_circle(Vector2.ZERO, big, Color(1.0, 0.4, 0.1, blast * 2.0))
		draw_circle(Vector2.ZERO, big * 0.6, Color(1.0, 0.85, 0.4, blast * 3.0))
		draw_arc(Vector2.ZERO, big, 0.0, TAU, 32, Color(1.0, 0.8, 0.4, blast * 3.0), 4.0)
	elif kind == "bomb":
		GearArt.draw_bomb(self, Vector2.ZERO, age)
	elif kind == "quill":
		GearArt.draw_quill(self, Vector2.ZERO, velocity.angle())
	else:
		GearArt.draw_arrow(self, Vector2.ZERO, velocity.angle())
