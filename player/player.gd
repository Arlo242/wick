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

@export_group("Magma Slam")
@export var can_slam := 0  # 1 once Wick has beaten the Magma Worm
@export var slam_speed := 1500.0
@export var slam_damage := 3
@export var slam_reach := 130.0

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

@export_group("Staffs")
## These are only more than 0 while that staff is in Wick's hand.
@export var zap_damage := 0
@export var freeze_seconds := 0.0
@export var gust_damage := 0
@export var blow_back := 0.0
@export var burns := 0
@export var zap_reach := 300.0
@export var gust_reach := 380.0
@export var hits_to_zap := 3  # every third hit does the staff's trick

@export_group("Fire breath spell")
## How long the wax lasts in lava, how fast it comes back, and how often
## Wick loses a flame once it is gone.
@export var wax_seconds := 9.0
@export var wax_back_seconds := 2.0
@export var melts_every := 1.1
@export var can_gate := 0  # 1 once Umber has taught Wick to open Firegates
@export var can_breathe := 0  # 1 once the shaman on the mountain has taught it
@export var breath_reach := 165.0
@export var breath_damage := 1
## Seconds between burns, and how long one ember lasts.
@export var breath_every := 0.24
@export var breath_per_ember := 0.45

@export_group("Wick rope")
@export var can_rope := 0  # 1 once Wick has found the rope in the library
@export var rope_reach := 360.0
## The rope pulls Wick in until it is this long, then he swings.
@export var rope_length := 170.0
@export var swing_push := 1000.0
@export var swing_top_speed := 680.0

@export_group("Swimming")
@export var can_swim := 0  # 1 once Wick has the Air Bubble
@export var swim_speed := 270.0

@export_group("Gliding")
@export var glides := 0  # 1 while Wick wears the Paper Wings
@export var glide_speed := 130.0

@export_group("Healing")
@export var max_embers := 9
@export var embers_to_heal := 3
@export var heal_seconds := 0.8

var health := 5
var embers := 0             # earned by hitting enemies, spent on healing
var beads := 0              # money, dropped by beaten enemies
var spikes := 0             # damage to enemies that hurt Wick, with Coral Armor
var lava_proof := 0         # 1 = lava, ink and water never hurt, with Obsidian Armor
var extra_beads := 0        # more beads from every enemy, with the Lucky Button
var gear := {}              # everything Wick owns from gear.gd
var pieces: Dictionary = {}  # how many pieces of coral and such
var slots := Gear.slots_at_start()  # what is in each slot, "" for nothing
var hand := "main"          # which weapon is in use: "main", "side" or "side2"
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
var slamming := false
var slam_hang := 0.0        # Wick stops in the air for a moment first
var slam_cooldown := 0.0
var storm := 0              # hits since the staff last did its trick
var breathing := false
var breath_time := 0.0      # how much longer the last ember burns
var burn_wait := 0.0
var wall_left := 0.0        # you can still jump just after letting go of a wall
var wall_side := 0.0        # which way is away from that wall
var push_left := 0.0        # no steering just after a wall jump
var hook: Node2D            # the hook Wick is hanging from
var last_hook: Node2D       # so the next throw picks another one
var next_hook: Node2D       # the hook a throw would reach now. It glows
var rope_now := 0.0         # how long the rope is at this moment
var rope_wish_left := 0.0   # remembers a throw pressed a bit too early
var same_hook_wait := 0.0
var flung := false          # let go of a rope, and still flying
var gliding := false
var waters: Array = []      # the water Wick is in now
var wax := 1.0              # melts away while Wick swims in lava, from 1 to 0
var melt_wait := 0.0        # until the next flame is lost, once the wax is gone
var held_by: Node2D         # the grabbing book that is holding Wick, if any
var bubble := 0.0           # how big the bubble around him is, 0 to 1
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
	slam_cooldown = maxf(slam_cooldown - delta, 0.0)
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
		breathing = false
		slamming = false
		hook = null
		return

	_melt(delta)
	bubble = move_toward(bubble, 1.0 if swimming() else 0.0, delta * 6.0)
	if not swimming():
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
	_heal(delta)
	_throw_rope(delta)
	if hook:
		_swing(delta)
		_attack()
	elif slamming or _wants_slam():
		_slam(delta)
	elif is_instance_valid(held_by):
		_struggle()
	elif heal_time > 0.0:
		velocity.x = 0.0  # Wick stands still while healing
		if swimming():
			velocity.y = 0.0
	else:
		_dash()
		if dash_left > 0.0:
			velocity = Vector2(facing * dash_speed, 0.0)
		elif swimming():
			_swim(delta)
			_switch_weapon()
			_attack()
			_cast_flare()
		else:
			_run(delta)
			_hold_wall()
			_jump()
			_glide()
			_switch_weapon()
			_attack()
			_cast_flare()
		_breathe(delta)
	move_and_slide()
	if hook:
		_pull_rope_tight()
	if slamming and is_on_floor():
		_land_slam()

	if is_on_floor():
		coyote_left = 0.1
		flung = false
		last_hook = null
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
	if absf(direction) > 0.1 and attack_left <= 0.0 and not breathing:
		facing = signf(direction)
	var top_speed := run_speed * (0.45 if breathing else 1.0)
	var change := 3600.0
	if flung and absf(velocity.x) > top_speed and direction * velocity.x >= 0.0:
		change = 380.0  # keeps the speed from the swing for a while
	velocity.x = move_toward(velocity.x, direction * top_speed, change * delta)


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


## Down and dash together, in the air.
func _wants_slam() -> bool:
	if can_slam < 1 or slam_cooldown > 0.0 or is_on_floor() or swimming() or knocked_left > 0.0 or dash_left > 0.0:
		return false
	if not Input.is_action_just_pressed("dash") or not Input.is_action_pressed("aim_down"):
		return false
	slamming = true
	slam_hang = 0.1
	velocity = Vector2.ZERO
	attack_left = 0.0
	flung = false
	Sfx.play("breath")
	return true


func _slam(delta: float) -> void:
	# Springy mushrooms and warm winds throw Wick up again, and that ends it
	if swimming() or slam_hang <= 0.0 and velocity.y < 0.0:
		slamming = false
		return
	slam_hang -= delta
	safe_left = maxf(safe_left, 0.08)
	velocity = Vector2(0.0, -30.0) if slam_hang > 0.0 else Vector2(0.0, slam_speed)


## Fire bursts out where Wick lands. It hurts enemies and breaks weak floors.
func _land_slam() -> void:
	slamming = false
	slam_cooldown = 0.3
	safe_left = maxf(safe_left, 0.35)
	Sfx.play("thud")
	Sfx.play("flare")
	get_tree().call_group("main", "add_shake", 9.0)
	var burst := Node2D.new()
	burst.set_script(preload("res://player/slam_burst.gd"))
	burst.position = position
	burst.reach = slam_reach
	get_tree().call_group("main", "add_to_room", burst)
	for weak in get_tree().get_nodes_in_group("weak_floors"):
		if weak.is_under(global_position):
			weak.slam_hit()
	var box := RectangleShape2D.new()
	box.size = Vector2(slam_reach * 2.0, 90.0)
	var search := PhysicsShapeQueryParameters2D.new()
	search.shape = box
	search.transform = Transform2D(0.0, global_position + Vector2(0, -35))
	search.collision_mask = 4  # the "enemies" layer
	search.collide_with_areas = true
	var struck: Array = []
	for found in get_world_2d().direct_space_state.intersect_shape(search):
		var target: Node2D = found.collider
		if target in struck or not target.has_method("take_hit"):
			continue
		struck.append(target)
		if struck.size() == 1 and "embers_per_hit" in target:
			_collect_embers(target)
		target.take_hit(slam_damage, Vector2(signf(target.global_position.x - global_position.x), -0.4))


## Hold the heal button on the ground to turn embers into one flame.
## Letting go or getting hurt stops it, and costs nothing.
func _heal(delta: float) -> void:
	var can_heal := health < max_health and embers >= embers_to_heal \
			and (is_on_floor() or swimming()) and knocked_left <= 0.0 and attack_left <= 0.0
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


## Holding jump while falling opens the Paper Wings.
func _glide() -> void:
	gliding = glides > 0 and Input.is_action_pressed("jump") and velocity.y > 0.0 and not is_on_floor() and wall_left <= 0.0
	if gliding:
		velocity.y = minf(velocity.y, glide_speed)


# --- The rope ---

## Hold the rope button to hang from the nearest hook. Letting go flings Wick
## off, and so does jumping, which also goes higher.
func _throw_rope(delta: float) -> void:
	rope_wish_left = maxf(rope_wish_left - delta, 0.0)
	same_hook_wait = maxf(same_hook_wait - delta, 0.0)
	next_hook = null
	if can_rope < 1 or hook:
		return
	next_hook = _best_hook()
	if Input.is_action_just_pressed("rope"):
		rope_wish_left = 0.3
	if rope_wish_left <= 0.0 or not Input.is_action_pressed("rope") or knocked_left > 0.0 or next_hook == null:
		return
	hook = next_hook
	next_hook = null
	rope_wish_left = 0.0
	rope_now = maxf(_rope_hand().distance_to(hook.global_position), rope_length)
	attack_left = 0.0
	dash_left = 0.0
	heal_time = 0.0
	dash_ready = true
	air_jump_ready = true
	flung = false
	Sfx.play("rope")


func _rope_hand() -> Vector2:
	return global_position + Vector2(0, -34)


## The closest hook in reach, but it likes hooks in the direction Wick goes.
## Holding up makes it pick a high one.
func _best_hook() -> Node2D:
	var hand := _rope_hand()
	var direction := Input.get_axis("move_left", "move_right")
	var way := signf(direction) if absf(direction) > 0.1 else facing
	var best: Node2D = null
	var best_score := INF
	for one: Node2D in get_tree().get_nodes_in_group("hooks"):
		var gap := one.global_position - hand
		if gap.length() > rope_reach or gap.y > 10.0 or one == last_hook and same_hook_wait > 0.0:
			continue
		var score := gap.length() - way * clampf(gap.x, -200.0, 200.0) * 0.9 + (150.0 if one == last_hook else 0.0)
		if Input.is_action_pressed("aim_up"):
			score += gap.y * 1.5
		if score >= best_score:
			continue
		var ray := PhysicsRayQueryParameters2D.create(hand, one.global_position, 1)
		if get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
			best = one
			best_score = score
	return best


func _swing(delta: float) -> void:
	var jumped := Input.is_action_just_pressed("jump")
	if jumped or not Input.is_action_pressed("rope") or knocked_left > 0.0:
		_let_go(jumped)
		return
	var direction := Input.get_axis("move_left", "move_right")
	if absf(direction) > 0.1:
		facing = signf(direction)
	velocity.x += direction * swing_push * delta
	velocity = velocity.limit_length(swing_top_speed)
	rope_now = move_toward(rope_now, rope_length, 650.0 * delta)


func _let_go(jumped: bool) -> void:
	last_hook = hook
	same_hook_wait = 0.45
	hook = null
	if knocked_left > 0.0:
		return
	flung = true
	can_cut_jump = false
	velocity.x *= 1.1
	velocity.y = minf(velocity.y, 0.0) * 0.6 - (jump_speed * 0.92 if jumped else 420.0)
	velocity.y = maxf(velocity.y, -jump_speed * 1.12)
	jump_wish_left = 0.0
	if not jumped:
		coyote_left = 0.12  # jumping just after letting go still counts
	Sfx.play("jump")


## Keeps Wick at the end of the rope, so gravity turns into a swing.
func _pull_rope_tight() -> void:
	var away := _rope_hand() - hook.global_position
	if away.length() <= rope_now:
		return
	var out := away.normalized()
	move_and_collide(out * (rope_now - away.length()))
	velocity -= out * maxf(velocity.dot(out), 0.0)
	if (_rope_hand() - hook.global_position).length() > rope_reach + 90.0:
		hook = null  # caught behind something


## Springy mushrooms call this. It always goes to full height.
func bounce(speed: float) -> void:
	if frozen or dead:
		return
	hook = null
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
	var ready := weapons_ready()
	if ready.size() < 2:
		return  # nothing to switch to yet
	hand = ready[(ready.find(hand) + 1) % ready.size()]
	Sfx.play("clink")
	_use_gear()


## The slots with a weapon in them, in the order the switch button goes.
func weapons_ready() -> Array:
	return ["main", "side", "side2"].filter(func(kind: String) -> bool: return slots[kind][0] != "")


func has_belt() -> bool:
	return slots.accessory.has("tool_belt")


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
	if weapon() == "quill":
		# Three quills at once, spread out like a fan
		for turn in [-0.2, 0.0, 0.2]:
			_throw_one(attack_direction.rotated(turn), turn == 0.0)  # only one gives embers
	else:
		_throw_one(attack_direction)


func _throw_one(direction: Vector2, earns := true) -> void:
	var thing := Node2D.new()
	thing.set_script(preload("res://player/thrown.gd"))
	thing.kind = weapon()
	thing.direction = direction
	thing.earns = earns
	thing.player = self
	thing.position = position + Vector2(0, -28) + attack_direction * 22.0
	get_tree().call_group("main", "add_to_room", thing)
	if weapon() == "hairpin":
		thrown = thing


## Hurts one thing. Swings, arrows and the boomerang all use this.
func strike(target: Node, direction: Vector2, earns := true) -> void:
	if earns and "embers_per_hit" in target:
		_collect_embers(target)
	target.take_hit(attack_damage, direction * (1.0 + blow_back))
	if target.is_in_group("zappable"):
		if burns > 0 and not target.dead:
			_put_effect(target, "burn", burns)
		storm += 1
		if storm >= hits_to_zap:
			storm = 0
			if zap_damage > 0:
				_zap(target)
			if freeze_seconds > 0.0 and not target.dead:
				_freeze(target)
			if gust_damage > 0:
				_gust(direction)
	get_tree().call_group("main", "add_shake", 3.0)


## Golems are too big to freeze, so the cold just hurts them a bit more.
func _freeze(target: Node2D) -> void:
	Sfx.play("clink")
	if "hits_to_stun" in target:
		target.take_hit(2, Vector2.ZERO)
	else:
		_put_effect(target, "ice", freeze_seconds)


## Burning or being frozen sits on the enemy as its own little node.
func _put_effect(target: Node2D, kind: String, amount: float) -> void:
	var old := target.get_node_or_null("Effect_" + kind)
	if old:
		old.left = amount
		return
	var effect := Node2D.new()
	effect.set_script(preload("res://player/effect.gd"))
	effect.name = "Effect_" + kind
	effect.kind = kind
	effect.left = amount
	target.add_child(effect)


## A gust of wind rolls on from Wick and throws back everything in its way.
func _gust(direction: Vector2) -> void:
	Sfx.play("breath")
	var middle := global_position + Vector2(0, -28)
	for node: Node2D in get_tree().get_nodes_in_group("zappable"):
		var gap: Vector2 = node.global_position + Vector2(0, -24) - middle
		var ahead := gap.dot(direction)
		if ahead > 0.0 and ahead < gust_reach and absf(gap.dot(direction.orthogonal())) < 80.0 and not node.dead and not node.get("harmless"):
			node.take_hit(gust_damage, direction * (1.0 + blow_back * 1.5))
	var wind := Node2D.new()
	wind.set_script(preload("res://player/gust.gd"))
	wind.position = middle
	wind.rotation = direction.angle()
	wind.reach = gust_reach
	get_parent().add_child(wind)


## Lightning jumps from the thing Wick hit to up to three others close by. If it
## is all alone, it takes the whole zap itself.
func _zap(first: Node2D) -> void:
	var middle := Vector2(0, -26)
	var others: Array = []
	for node in get_tree().get_nodes_in_group("zappable"):
		if node != first and not node.dead and not node.get("harmless") \
				and node.global_position.distance_to(first.global_position) < zap_reach:
			others.append(node)
	others.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		return a.global_position.distance_squared_to(first.global_position) < b.global_position.distance_squared_to(first.global_position))
	others = others.slice(0, 3)
	if others.is_empty() and not first.dead:
		others = [first]
	var path := PackedVector2Array([global_position + middle, first.global_position + middle])
	for other: Node2D in others:
		if other != first:
			path.append(other.global_position + middle)
		other.take_hit(zap_damage, Vector2(signf(other.global_position.x - global_position.x), 0))
	var spark := Node2D.new()
	spark.set_script(preload("res://player/zap.gd"))
	spark.path = path
	first.get_parent().add_child(spark)
	Sfx.play("zap")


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


## Hold the button to breathe fire. It burns everything close in front of Wick,
## melts ice, and slowly uses up embers.
func _breathe(delta: float) -> void:
	breathing = can_breathe > 0 and Input.is_action_pressed("breathe") and dash_left <= 0.0 \
			and knocked_left <= 0.0 and attack_left <= 0.0 and (breath_time > 0.0 or embers > 0)
	if can_breathe > 0 and Input.is_action_just_pressed("breathe") and not breathing:
		Sfx.play("fizzle")
	if not breathing:
		return
	breath_time -= delta
	if breath_time <= 0.0:
		if embers <= 0:
			breathing = false
			return
		set_embers(embers - 1)
		breath_time = breath_per_ember
	burn_wait -= delta
	if burn_wait > 0.0:
		return
	burn_wait = breath_every
	Sfx.play("breath")
	var mouth := global_position + Vector2(0, -28)
	var space := get_world_2d().direct_space_state
	var ray := PhysicsRayQueryParameters2D.create(mouth, mouth + Vector2(facing * breath_reach, 0), 1)
	var wall := space.intersect_ray(ray)
	var reach := breath_reach
	if not wall.is_empty():
		reach = absf(wall.position.x - mouth.x)
		if wall.collider.has_method("melt"):
			wall.collider.melt()
	var box := RectangleShape2D.new()
	box.size = Vector2(maxf(reach, 20.0), 66)
	var search := PhysicsShapeQueryParameters2D.new()
	search.shape = box
	search.transform = Transform2D(0.0, mouth + Vector2(facing * reach / 2.0, 0))
	search.collision_mask = 4  # the "enemies" layer
	search.collide_with_areas = true
	for found in space.intersect_shape(search):
		if found.collider.has_method("take_hit"):
			found.collider.take_hit(breath_damage, Vector2(facing, 0))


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
		if enemy.has_method("take_hit") and not enemy.dead and not enemy.get("harmless") and not enemy.is_in_group("frozen"):
			hurt_from(enemy.global_position.x)
			if spikes > 0:
				enemy.take_hit(spikes, Vector2(signf(enemy.global_position.x - global_position.x), 0))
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
	slamming = false
	heal_time = 0.0
	dash_left = 0.0
	hook = null
	velocity = knockback
	Sfx.play("hurt")
	get_tree().call_group("main", "add_shake", 7.0)
	if health <= 0:
		dead = true
		set_embers(0)
		died.emit()


# --- Swimming ---

## All water calls this. Without the Air Bubble it is just as bad as before.
func enter_water(water: Node2D) -> void:
	if can_swim < 1:
		fell_in_water()
		return
	dive_in(water)


## Lava slowly melts the wax off Wick, even inside the obsidian ball. When it
## is all gone, he starts to lose flames. Out of the lava it comes back fast.
func _melt(delta: float) -> void:
	if not swimming() or not waters.any(func(water: Node2D) -> bool: return water.lava):
		wax = minf(wax + delta / wax_back_seconds, 1.0)
		melt_wait = 0.0
		return
	wax = maxf(wax - delta / wax_seconds, 0.0)
	if wax > 0.0:
		return
	melt_wait -= delta
	if melt_wait <= 0.0:
		melt_wait = melts_every
		take_damage(velocity)
		knocked_left = 0.0


# --- Being held ---

func can_be_held() -> bool:
	return not is_instance_valid(held_by) and safe_left <= 0.0 and not frozen and not dead and not slamming


func hold_still(by: Node2D) -> void:
	held_by = by
	hook = null
	dash_left = 0.0
	heal_time = 0.0


## Stuck! Wick can still fight, and every jump pulls a little harder.
func _struggle() -> void:
	velocity.x = 0.0
	velocity.y = maxf(velocity.y, 0.0)
	global_position.x = move_toward(global_position.x, held_by.global_position.x, 3.0)
	if Input.is_action_just_pressed("jump"):
		held_by.tug()
		jump_wish_left = 0.0
		return
	_switch_weapon()
	_attack()
	_cast_flare()


func dive_in(water: Node2D) -> void:
	if waters.is_empty():
		Sfx.play("splash")
		velocity.y *= 0.4
	waters.append(water)
	hook = null
	flung = false


func leave_water(water: Node2D) -> void:
	waters.erase(water)


func swimming() -> bool:
	waters = waters.filter(func(water: Variant) -> bool: return is_instance_valid(water) and water.is_inside_tree())
	return not waters.is_empty()


## In water Wick can go any way. Jump is a quick kick upwards, or a big leap
## when his head is out of the water.
func _swim(delta: float) -> void:
	dash_ready = true
	air_jump_ready = true
	coyote_left = 0.0
	gliding = false
	if knocked_left > 0.0:
		return
	var wish := Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("aim_up", "aim_down")).limit_length(1.0)
	if absf(wish.x) > 0.1 and attack_left <= 0.0 and not breathing:
		facing = signf(wish.x)
	velocity = velocity.move_toward(wish * swim_speed + Vector2(0, 14), 1500.0 * delta)
	var surface: float = waters[0].global_position.y
	for water: Node2D in waters:
		surface = minf(surface, water.global_position.y)
	if Input.is_action_just_pressed("jump"):
		if global_position.y - 62.0 < surface:
			velocity.y = -sqrt(2.0 * gravity * waters[0].leap_height)
			can_cut_jump = true
			Sfx.play("splash")
		else:
			velocity.y = -430.0
			Sfx.play("flutter")


## Water calls this: lose a flame, then go back to solid ground.
func fell_in_water() -> void:
	if dead or frozen:
		return
	Sfx.play("splash")
	if lava_proof < 1:
		take_damage(Vector2.ZERO)
	if not dead:
		global_position = last_safe_spot


## Pieces of coral and such, for the smith to make things from.
func add_piece(kind: String) -> void:
	pieces[kind] = pieces.get(kind, 0) + 1
	Sfx.play("lantern")
	var words := "You found a piece of %s! You have %d." % [kind, pieces[kind]]
	for item in Gear.ITEMS:
		if item.get("made_of", "") == kind and not gear.has(item.id):
			words = "You found a piece of %s!   %d of %d" % [kind, pieces[kind], item.pieces]
			if pieces[kind] >= item.pieces:
				words += "\n" + ("The glassblower in Emberhold" if item.seller == "forge" else "The smith in the village") + " can make something from these."
	get_tree().call_group("hud", "show_message", words)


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
	var before: String = row[number]
	var other := row.find(id) if id != "" else -1
	if other >= 0:
		row[other] = row[number]
	row[number] = id
	if id != "" and kind in ["side", "side2"]:
		# The same weapon can't be in both side slots
		var twin: Array = slots["side2" if kind == "side" else "side"]
		if twin[0] == id:
			twin[0] = before
	_use_gear()


## Works out every number again from what Wick is wearing and holding.
func _use_gear() -> void:
	if not has_belt():
		slots["side2"] = [""]
	if slots[hand][0] == "":
		hand = "main"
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
	return {"can_dash": can_dash, "can_double_jump": can_double_jump, "can_cast": can_cast, "beads": beads, "gear": gear, "pieces": pieces, "slots": slots, "hand": hand}


func use_saved(things: Dictionary) -> void:
	can_dash = things.can_dash
	can_double_jump = things.get("can_double_jump", false)
	can_cast = things.can_cast
	gear = things.gear
	pieces = things.get("pieces", {})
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
	if not slots.has("side2"):
		slots["side2"] = [""]
	_use_gear()
	add_beads(things.beads - beads)
	refill()


## Forgets everything Wick has found, for starting again.
func new_game() -> void:
	can_dash = false
	can_double_jump = false
	can_cast = false
	gear.clear()
	pieces.clear()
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
	wax = 1.0
	health_changed.emit(health, max_health)


func place_at(spot: Vector2) -> void:
	position = spot
	last_safe_spot = spot
	held_by = null
	velocity = Vector2.ZERO
	hook = null
	last_hook = null
	flung = false
	gliding = false
	attack_left = 0.0
	dash_left = 0.0
	safe_left = 0.6
	knocked_left = 0.0
	slamming = false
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
