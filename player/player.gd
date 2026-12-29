extends CharacterBody2D
## Wick, the hero. Click the Player node in player.tscn to change these
## numbers in the Inspector on the right, no coding needed.

const Gear := preload("res://player/gear.gd")

signal health_changed(health: int, max_health: int)
signal embers_changed(embers: int, max_embers: int)
signal beads_changed(beads: int)
signal died

@export_group("Moving")
@export var run_speed := 330.0
@export var jump_speed := 820.0
@export var gravity := 2200.0
@export var max_fall_speed := 900.0

@export_group("Double jump")
@export var can_double_jump := false  # The prize in the Moth Nest
@export var double_jump_speed := 740.0

@export_group("Wall jump")
@export var wall_jumps := 0  # 1 while Wick wears the Clockwork Claws
@export var wall_jump_speed := 780.0
@export var wall_push := 330.0
@export var wall_slide_speed := 130.0

@export_group("Dashing")
@export var can_dash := false  # Wick finds this in the Moth Gallery
@export var dash_speed := 900.0
@export var dash_seconds := 0.18
@export var dash_wait := 0.45

@export_group("Fighting")
@export var max_health := 5
@export var attack_damage := 1
@export var attack_seconds := 0.14
@export var attack_wait := 0.32
@export var attack_reach := 0.0  # extra pixels, for long weapons
@export var bounce_speed := 680.0
@export var safe_seconds_after_hurt := 1.2

@export_group("Flare spell")
@export var can_cast := false  # The Golem of Stone leaves this behind
@export var flare_cost := 3
@export var flare_damage := 3
@export var flare_wait := 0.5
@export var flare_size := 1.0

@export_group("Healing")
@export var max_embers := 9
@export var embers_to_heal := 3
@export var heal_seconds := 0.8

var health := 5
var embers := 0             # earned by hitting enemies, spent on healing
var beads := 0              # money, dropped by beaten enemies
var extra_beads := 0        # more beads from every enemy, with the Lucky Button
var gear := {}              # everything Wick owns from gear.gd
var slots := Gear.slots_at_start()  # what is in each slot, "" for nothing
var hand := "main"          # which weapon is in use, "main" or "side"
var worn := {}              # everything that counts right now
var numbers_at_start := {}  # so a new game can undo the gear
var heal_time := 0.0        # how long the heal button has been held
var facing := 1.0
var frozen := false
var dead := false

var attack_direction := Vector2.RIGHT
var attack_left := 0.0      # seconds left in this swing
var attack_cooldown := 0.0
var dash_left := 0.0        # seconds left in this dash
var dash_cooldown := 0.0
var dash_ready := true      # one dash per jump, back when you land
var air_jump_ready := true  # one extra jump, back when you land or bounce
var flare_cooldown := 0.0
var wall_left := 0.0        # you can still jump just after letting go of a wall
var wall_side := 0.0        # which way is away from that wall
var push_left := 0.0        # no steering just after a wall jump
var thrown: Node2D          # the boomerang, while it is in the air
var safe_left := 0.0        # can't be hurt while this is above 0
var knocked_left := 0.0     # no steering while this is above 0
var coyote_left := 0.0      # you can still jump just after leaving a ledge
var talk_wish_left := 0.0   # remembers a talk button pressed just before landing
var jump_wish_left := 0.0   # remembers a jump pressed just before landing
var already_hit: Array = []
var last_safe_spot := Vector2.ZERO
var was_on_floor := true
var can_cut_jump := false    # letting go of jump only shortens a real jump

@onready var art: Node2D = $Art
@onready var hurtbox: Area2D = $Hurtbox


func _ready() -> void:
	add_to_group("player")
	platform_on_leave = PLATFORM_ON_LEAVE_ADD_UPWARD_VELOCITY  # a rising lift helps a jump
	health = max_health
	for item in Gear.ITEMS:
		for number in item.adds:
			numbers_at_start[number] = get(number)
	_add_starting_gear()
	_use_gear()


func _physics_process(delta: float) -> void:
	attack_left = maxf(attack_left - delta, 0.0)
	attack_cooldown = maxf(attack_cooldown - delta, 0.0)
	dash_left = maxf(dash_left - delta, 0.0)
	dash_cooldown = maxf(dash_cooldown - delta, 0.0)
	flare_cooldown = maxf(flare_cooldown - delta, 0.0)
	safe_left = maxf(safe_left - delta, 0.0)
	knocked_left = maxf(knocked_left - delta, 0.0)
	wall_left = maxf(wall_left - delta, 0.0)
	push_left = maxf(push_left - delta, 0.0)
	coyote_left = maxf(coyote_left - delta, 0.0)
	jump_wish_left = maxf(jump_wish_left - delta, 0.0)
	talk_wish_left = maxf(talk_wish_left - delta, 0.0)
	if frozen or dead:
		velocity = Vector2.ZERO
		heal_time = 0.0
		return

	velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
	_heal(delta)
	if heal_time > 0.0:
		velocity.x = 0.0  # Wick stands still while healing
	else:
		_dash()
		if dash_left > 0.0:
			velocity = Vector2(facing * dash_speed, 0.0)
		else:
			_run(delta)
			_hold_wall()
			_jump()
			_switch_weapon()
			_attack()
			_cast_flare()
	move_and_slide()

	if is_on_floor():
		coyote_left = 0.1
		dash_ready = true
		air_jump_ready = true
		if not was_on_floor:
			Sfx.play("land")
		_remember_safe_spot()
	was_on_floor = is_on_floor()
	_check_enemies()


## Villagers and lanterns ask this when Wick is close to them.
func wants_to_talk() -> bool:
	if Input.is_action_just_pressed("talk"):
		talk_wish_left = 0.25
	if talk_wish_left <= 0.0 or not is_on_floor():
		return false
	talk_wish_left = 0.0
	return true


func _run(delta: float) -> void:
	if knocked_left > 0.0 or push_left > 0.0:
		return
	var direction := Input.get_axis("move_left", "move_right")
	if absf(direction) > 0.1 and attack_left <= 0.0:
		facing = signf(direction)
	velocity.x = move_toward(velocity.x, direction * run_speed, 3600.0 * delta)


## With the Clockwork Claws, pushing against a wall makes Wick slide slowly.
func _hold_wall() -> void:
	if wall_jumps < 1 or is_on_floor() or not is_on_wall() or knocked_left > 0.0:
		return
	var direction := Input.get_axis("move_left", "move_right")
	if direction * get_wall_normal().x > -0.1:
		return
	wall_side = signf(get_wall_normal().x)
	wall_left = 0.1
	velocity.y = minf(velocity.y, wall_slide_speed)


func _dash() -> void:
	if not can_dash or not dash_ready or dash_cooldown > 0.0 or knocked_left > 0.0:
		return
	if Input.is_action_just_pressed("dash"):
		var direction := Input.get_axis("move_left", "move_right")
		if absf(direction) > 0.1:
			facing = signf(direction)
		dash_left = dash_seconds
		dash_cooldown = dash_wait
		dash_ready = false
		attack_left = 0.0
		Sfx.play("dash")


## Hold the heal button on the ground to turn embers into one flame.
## Letting go or getting hurt stops it, and costs nothing.
func _heal(delta: float) -> void:
	var can_heal := health < max_health and embers >= embers_to_heal \
			and is_on_floor() and knocked_left <= 0.0 and attack_left <= 0.0
	if not can_heal or not Input.is_action_pressed("heal"):
		heal_time = 0.0
		return
	heal_time += delta
	if heal_time >= heal_seconds:
		heal_time = 0.0
		health += 1
		health_changed.emit(health, max_health)
		set_embers(embers - embers_to_heal)
		Sfx.play("heal")


func set_embers(amount: int) -> void:
	embers = clampi(amount, 0, max_embers)
	embers_changed.emit(embers, max_embers)


func _jump() -> void:
	if Input.is_action_just_pressed("jump"):
		jump_wish_left = 0.12
	if jump_wish_left > 0.0 and coyote_left > 0.0 and knocked_left <= 0.0:
		velocity.y = -jump_speed
		can_cut_jump = true
		jump_wish_left = 0.0
		coyote_left = 0.0
		Sfx.play("jump")
	elif jump_wish_left > 0.0 and wall_left > 0.0 and knocked_left <= 0.0:
		velocity = Vector2(wall_side * wall_push, -wall_jump_speed)
		facing = wall_side
		push_left = 0.13
		wall_left = 0.0
		jump_wish_left = 0.0
		can_cut_jump = true
		dash_ready = true
		Sfx.play("jump")
	elif Input.is_action_just_pressed("jump") and can_double_jump and air_jump_ready \
			and not is_on_floor() and knocked_left <= 0.0:
		velocity.y = -double_jump_speed
		can_cut_jump = true
		air_jump_ready = false
		jump_wish_left = 0.0
		Sfx.play("flutter")
		var puff := Node2D.new()
		puff.set_script(preload("res://player/puff.gd"))
		puff.position = position
		get_tree().call_group("main", "add_to_room", puff)
	# Letting go early makes a shorter jump.
	if can_cut_jump and Input.is_action_just_released("jump") and velocity.y < -250.0:
		velocity.y = -250.0


## Springy mushrooms call this. It always goes to full height.
func bounce(speed: float) -> void:
	if frozen or dead:
		return
	velocity.y = -speed
	can_cut_jump = false
	coyote_left = 0.0
	jump_wish_left = 0.0
	dash_left = 0.0
	dash_ready = true
	air_jump_ready = true


## Switches between the main and the side weapon Wick packed at a lantern.
func _switch_weapon() -> void:
	if not Input.is_action_just_pressed("switch_weapon") or attack_left > 0.0:
		return
	if slots.side[0] == "":
		return  # nothing to switch to yet
	hand = "side" if hand == "main" else "main"
	Sfx.play("clink")
	_use_gear()


## The weapon in Wick's hand, by its id in gear.gd.
func weapon() -> String:
	return slots[hand][0]


func _attack() -> void:
	if Input.is_action_just_pressed("attack") and attack_cooldown <= 0.0:
		attack_direction = Vector2(facing, 0)
		if Input.is_action_pressed("aim_up"):
			attack_direction = Vector2.UP
		elif Input.is_action_pressed("aim_down") and not is_on_floor():
			attack_direction = Vector2.DOWN
		if throws() and is_instance_valid(thrown):
			return  # the boomerang isn't back yet
		attack_left = attack_seconds
		attack_cooldown = attack_wait
		already_hit.clear()
		Sfx.play("swing")
		if throws():
			_throw()
	if attack_left > 0.0 and not throws():
		_hit_things_in_front()


## True if the weapon in Wick's hand shoots something.
func throws() -> bool:
	return Gear.find(weapon()).has("throws")


func _throw() -> void:
	var thing := Node2D.new()
	thing.set_script(preload("res://player/thrown.gd"))
	thing.kind = weapon()
	thing.direction = attack_direction
	thing.player = self
	thing.position = position + Vector2(0, -28) + attack_direction * 22.0
	get_tree().call_group("main", "add_to_room", thing)
	if weapon() == "hairpin":
		thrown = thing


## Hurts one thing. Swings, arrows and the boomerang all use this.
func strike(target: Node, direction: Vector2) -> void:
	if "embers_per_hit" in target:
		_collect_embers(target)
	target.take_hit(attack_damage, direction)
	get_tree().call_group("main", "add_shake", 3.0)


func _hit_things_in_front() -> void:
	var box := RectangleShape2D.new()
	box.size = Vector2(84 + attack_reach, 62) if attack_direction.x != 0.0 else Vector2(66, 80 + attack_reach)
	var search := PhysicsShapeQueryParameters2D.new()
	search.shape = box
	search.transform = Transform2D(0.0, global_position + Vector2(0, -28) + attack_direction * (54.0 + attack_reach / 2.0))
	search.collision_mask = 4  # the "enemies" layer
	search.collide_with_areas = true
	for found in get_world_2d().direct_space_state.intersect_shape(search):
		var target: Node = found.collider
		if target in already_hit or not target.has_method("take_hit"):
			continue
		already_hit.append(target)
		strike(target, attack_direction)
		get_tree().call_group("main", "hit_pause", 0.05)
		if attack_direction == Vector2.DOWN:
			velocity.y = -bounce_speed
			can_cut_jump = false
			dash_ready = true
			air_jump_ready = true
		elif attack_direction.x != 0.0:
			velocity.x = -attack_direction.x * 260.0


func _cast_flare() -> void:
	if not can_cast or flare_cooldown > 0.0 or knocked_left > 0.0:
		return
	if not Input.is_action_just_pressed("spell"):
		return
	if embers < flare_cost:
		Sfx.play("fizzle")
		return
	set_embers(embers - flare_cost)
	flare_cooldown = flare_wait
	velocity.x = -facing * 220.0
	Sfx.play("flare")
	get_tree().call_group("main", "add_shake", 4.0)
	var flare := Node2D.new()
	flare.set_script(preload("res://player/flare.gd"))
	flare.direction = facing
	flare.damage = flare_damage
	flare.size = flare_size
	flare.kind = "fox" if worn.has("fox_fire") else "blue" if worn.has("blue_fire") else "plain"
	flare.position = position + Vector2(facing * 6.0, -30)
	get_tree().call_group("main", "add_to_room", flare)


func _collect_embers(enemy: Node2D) -> void:
	set_embers(embers + enemy.embers_per_hit)
	for i in enemy.embers_per_hit:
		var spark := Node2D.new()
		spark.set_script(preload("res://player/ember.gd"))
		spark.position = enemy.position + Vector2(0, -24)
		spark.player = self
		enemy.get_parent().add_child(spark)


func _check_enemies() -> void:
	if safe_left > 0.0:
		return
	for enemy in hurtbox.get_overlapping_bodies():
		if enemy.has_method("take_hit") and not enemy.dead and not enemy.get("harmless"):
			hurt_from(enemy.global_position.x)
			return


## Anything dangerous can call this. It knocks Wick away from that side.
func hurt_from(danger_x: float) -> void:
	if safe_left > 0.0 or frozen or dead:
		return
	var away := signf(global_position.x - danger_x)
	take_damage(Vector2((away if away != 0.0 else 1.0) * 380.0, -380.0))


func take_damage(knockback: Vector2) -> void:
	if dead:
		return
	health -= 1
	health_changed.emit(health, max_health)
	safe_left = safe_seconds_after_hurt
	knocked_left = 0.22
	heal_time = 0.0
	dash_left = 0.0
	velocity = knockback
	Sfx.play("hurt")
	get_tree().call_group("main", "add_shake", 7.0)
	if health <= 0:
		dead = true
		set_embers(0)
		died.emit()


## Water calls this: lose a flame, then go back to solid ground.
func fell_in_water() -> void:
	if dead or frozen:
		return
	Sfx.play("splash")
	take_damage(Vector2.ZERO)
	if not dead:
		global_position = last_safe_spot


func add_beads(amount: int) -> void:
	beads += amount
	beads_changed.emit(beads)


## Wick now owns something from gear.gd. Most of it has to be put in a slot
## at a lantern first.
func get_gear(item: Dictionary) -> void:
	gear[item.id] = true
	_use_gear()


func _add_starting_gear() -> void:
	for item in Gear.ITEMS:
		if item.has("at_start"):
			gear[item.id] = true


## Puts something in a slot, or empties it with "". If it is in another slot
## already, the two change places.
func put_in_slot(kind: String, number: int, id: String) -> void:
	var row: Array = slots[kind]
	var other := row.find(id) if id != "" else -1
	if other >= 0:
		row[other] = row[number]
	row[number] = id
	if slots.side[0] == "":
		hand = "main"
	_use_gear()


## Works out every number again from what Wick is wearing and holding.
func _use_gear() -> void:
	worn.clear()
	for item in Gear.ITEMS:
		if gear.has(item.id) and item.has("always_on"):
			worn[item.id] = true
	for id: String in slots.armor + slots.accessory + [weapon()]:
		if id != "":
			worn[id] = true
	for number in numbers_at_start:
		set(number, numbers_at_start[number])
	for item in Gear.ITEMS:
		if worn.has(item.id):
			for number in item.adds:
				set(number, get(number) + item.adds[number])
	health = mini(health, max_health)
	health_changed.emit(health, max_health)
	set_embers(embers)


## What the save file remembers about Wick.
func things_to_save() -> Dictionary:
	return {"can_dash": can_dash, "can_double_jump": can_double_jump, "can_cast": can_cast, "beads": beads, "gear": gear, "slots": slots, "hand": hand}


func use_saved(things: Dictionary) -> void:
	can_dash = things.can_dash
	can_double_jump = things.get("can_double_jump", false)
	can_cast = things.can_cast
	gear = things.gear
	var worn_before: Dictionary = things.get("worn", {})
	if gear.has("wax_heart"):  # what a keeper's flame was called in older saves
		gear.erase("wax_heart")
		gear["keeper_flame_2"] = true
	# Saves from before Blue Fire existed: whoever has Fox Fire knows it too
	for item in Gear.ITEMS:
		if gear.has(item.id) and item.has("needs"):
			gear[item.needs] = true
	_add_starting_gear()
	slots = things.get("slots", {})
	hand = things.get("hand", "main")
	if slots.is_empty():
		# Saves from before there were slots: keep on what Wick was wearing
		slots = Gear.slots_at_start()
		hand = "main"
		for id: String in worn_before:
			var item := Gear.find(id)
			if id == "blue_match":
				slots.main[0] = id
			elif item.has("slot") and slots[item.slot].has(""):
				slots[item.slot][slots[item.slot].find("")] = id
	_use_gear()
	add_beads(things.beads - beads)
	refill()


## Forgets everything Wick has found, for starting again.
func new_game() -> void:
	can_dash = false
	can_double_jump = false
	can_cast = false
	gear.clear()
	slots = Gear.slots_at_start()
	hand = "main"
	_add_starting_gear()
	_use_gear()
	add_beads(-beads)
	set_embers(0)
	refill()


func refill() -> void:
	dead = false
	health = max_health
	health_changed.emit(health, max_health)


func place_at(spot: Vector2) -> void:
	position = spot
	last_safe_spot = spot
	velocity = Vector2.ZERO
	attack_left = 0.0
	dash_left = 0.0
	safe_left = 0.6
	knocked_left = 0.0
	was_on_floor = true


## Only remembers a spot if there is floor on both sides, so water never
## puts you back right on the edge.
func _remember_safe_spot() -> void:
	var space := get_world_2d().direct_space_state
	for side in [-34.0, 34.0]:
		var from := global_position + Vector2(side, -10)
		var ray := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 24), 1)
		var ground := space.intersect_ray(ray)
		if ground.is_empty() or ground.collider.has_method("is_safe") and not ground.collider.is_safe():
			return
	last_safe_spot = global_position
