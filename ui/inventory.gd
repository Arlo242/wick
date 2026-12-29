extends ColorRect
## The inventory. It opens when Wick rests at a lit lantern, and that is the
## only place where gear can be changed. Pick a slot on the left, then pick
## what goes in it on the right. The mouse works too.

const Gear := preload("res://player/gear.gd")
const GearArt := preload("res://player/gear_art.gd")
const GOLD := Color(1, 0.76, 0.4)
const CREAM := Color(1, 0.95, 0.86)
const GREY := Color(0.72, 0.66, 0.76)
const MOST_ROWS := 8
const BOX := Rect2(170, 50, 940, 580)

var player: Node2D
var spots: Array = []     # every slot, as [kind, number]
var spot := 0             # the slot that is picked
var choosing := false     # true while picking what goes in it
var top := 0             # the first row in sight, when the list scrolls
var things: Array = []    # what could go in the picked slot, "" for nothing
var choice := 0
var remark := ""
var time := 0.0
var closing := false


func start(saved: bool) -> void:
	player = get_tree().get_first_node_in_group("player")
	player.frozen = true
	spot = 0
	_find_spots()
	choosing = false
	remark = "Game saved. Your flames are full again." if saved else "The game could not be saved. Your flames are full again."
	_find_things()
	show()


func _process(delta: float) -> void:
	if visible:
		time += delta
		queue_redraw()


## Returns true if the inventory used this button press.
func use_input(event: InputEvent) -> bool:
	if closing:
		return true
	if not visible:
		return false
	if event is InputEventMouse:
		_use_mouse(event)
	elif event.is_echo() or event is InputEventJoypadMotion and not _just_pushed(event):
		pass
	elif event.is_action_pressed("pause"):
		if choosing:
			_stop_choosing()
		else:
			_close()
	elif event.is_action_pressed("aim_up"):
		_move(-1)
	elif event.is_action_pressed("aim_down"):
		_move(1)
	elif event.is_action_pressed("move_left"):
		if choosing:
			_stop_choosing()
	elif event.is_action_pressed("move_right"):
		if not choosing:
			_pick()
	elif event.is_action_pressed("jump") or event.is_action_pressed("attack") \
			or event.is_action_pressed("ui_accept") or event.is_action_pressed("talk"):
		_pick()
	return true


## A stick sends lots of small moves. Only the first push counts.
func _just_pushed(event: InputEvent) -> bool:
	for action in ["aim_up", "aim_down", "move_left", "move_right"]:
		if event.is_action_pressed(action) and Input.is_action_just_pressed(action):
			return true
	return false


func _use_mouse(event: InputEventMouse) -> void:
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	for i in spots.size():
		if _slot_box(i).has_point(event.position) and (click or not choosing):
			if i != spot:
				spot = i
				remark = ""
				_find_things()
			if click:
				choosing = false
				_pick()
			return
	for i in things.size():
		if _thing_box(i).has_point(event.position) and choosing:
			choice = i
			if click:
				_pick()
			return


func _move(step: int) -> void:
	remark = ""
	if choosing:
		choice = posmod(choice + step, things.size())
		_scroll()
	else:
		spot = posmod(spot + step, spots.size())
		_find_things()
	Sfx.play("talk")


## Every slot Wick has. The second side slot only shows with the Tool Belt on.
func _find_spots() -> void:
	var here: Array = spots[spot] if spot < spots.size() else []
	spots = []
	for kind: String in Gear.SLOTS:
		if kind == "side2" and not player.has_belt():
			continue
		for number in Gear.SLOTS[kind]:
			spots.append([kind, number])
	spot = maxi(spots.find(here), 0)


## What could go in the picked slot: everything of that kind, or nothing.
func _find_things() -> void:
	things = []
	for item in Gear.ITEMS:
		if item.get("slot", "") == spots[spot][0].trim_suffix("2") and player.gear.has(item.id):
			things.append(item.id)
	if spots[spot][0] != "main":
		things.append("")  # Wick always keeps a main weapon
	choice = maxi(things.find(_inside(spot)), 0) if _inside(spot) != "" else 0
	top = 0
	_scroll()


## Keeps the chosen thing in sight.
func _scroll() -> void:
	top = clampi(top, choice - MOST_ROWS + 1, choice)


func _inside(i: int) -> String:
	return player.slots[spots[i][0]][spots[i][1]]


func _pick() -> void:
	remark = ""
	if not choosing:
		if things == [""]:
			remark = "You don't have anything for this slot yet."
			Sfx.play("fizzle")
			return
		choosing = true
		Sfx.play("talk")
		return
	player.put_in_slot(spots[spot][0], spots[spot][1], things[choice])
	player.refill()
	get_tree().get_first_node_in_group("main").save_at_lantern()
	Sfx.play("heal")
	choosing = false
	_find_spots()
	_find_things()


func _stop_choosing() -> void:
	choosing = false
	remark = ""
	_find_things()
	Sfx.play("talk")


func _close() -> void:
	hide()
	# Wait a moment, so the button that closed this doesn't also make Wick jump
	closing = true
	for i in 2:
		await get_tree().physics_frame
	closing = false
	if not get_parent().get_parent().busy:
		player.frozen = false


func _slot_box(i: int) -> Rect2:
	var high := 380.0 / spots.size()
	return Rect2(BOX.position + Vector2(36, 92 + i * high), Vector2(400, high - 8.0))


## The rows get thinner when there are more things, and a long list scrolls.
func _thing_box(i: int) -> Rect2:
	if i < top or i >= top + MOST_ROWS:
		return Rect2()  # scrolled out of sight
	var high := minf(66.0, 344.0 / mini(things.size(), MOST_ROWS))
	return Rect2(BOX.position + Vector2(480, 120 + (i - top) * high), Vector2(424, high - 4.0))


func _draw() -> void:
	draw_rect(BOX, Color(0.07, 0.05, 0.1, 0.97))
	draw_rect(BOX, Color(GOLD, 0.55), false, 2.0)
	_write("Inventory", BOX.position + Vector2(36, 56), 34, GOLD)
	draw_line(BOX.position + Vector2(458, 92), BOX.position + Vector2(458, 464), Color(GOLD, 0.25), 2.0)
	for i in spots.size():
		_draw_slot(i)
	_write("What goes here?" if choosing else "You have:", BOX.position + Vector2(480, 106), 18, GREY)
	for i in range(top, mini(top + MOST_ROWS, things.size())):
		_draw_thing(i)
	if things.size() > MOST_ROWS:
		_write("%d of %d" % [choice + 1, things.size()] if choosing else "%d things" % (things.size() - 1), BOX.position + Vector2(820, 106), 16, GREY)
	var id: String = things[choice] if choosing else _inside(spot)
	var about: String = Gear.find(id).about if id != "" else "Nothing in this slot."
	_write(remark if remark != "" else about, BOX.position + Vector2(36, 506), 21, CREAM)
	_write(_found(), BOX.position + Vector2(36, 548), 17, GREY)
	_write("Up / Down: choose      Space: put it there      Esc: back" if choosing else "Up / Down: choose a slot      Space: change it      Esc: leave",
		Vector2(0, BOX.end.y + 36), 17, GREY, size.x)


func _draw_slot(i: int) -> void:
	var box := _slot_box(i)
	var kind: String = spots[i][0]
	var id := _inside(i)
	var picked := i == spot
	draw_rect(box, Color(GOLD, 0.15 if picked else 0.04))
	if picked:
		draw_rect(box, Color(GOLD, 0.35 if choosing else 0.9), false, 2.0)
	var half := box.size.y / 2.0
	var middle := box.position + Vector2(40, half)
	draw_circle(middle, half - 5.0, Color(0.02, 0.02, 0.05, 0.8))
	draw_arc(middle, half - 5.0, 0.0, TAU, 32, Color(GREY, 0.4), 1.5)
	if id != "":
		_draw_icon(id, middle, half / 40.0)
	var label: String = Gear.SLOT_NAMES[kind]
	if Gear.SLOTS[kind] > 1:
		label += " %d" % (spots[i][1] + 1)
	if kind == player.hand:
		label += "   (in your hand)"
	_write(label, box.position + Vector2(84, half - 8.0), 16, GREY)
	_write(Gear.find(id).name if id != "" else "Empty", box.position + Vector2(84, half + 17.0), 22, CREAM if id != "" else Color(GREY, 0.6))


func _draw_thing(i: int) -> void:
	var box := _thing_box(i)
	var id: String = things[i]
	var picked := choosing and i == choice
	if picked:
		draw_rect(box, Color(GOLD, 0.15))
		draw_rect(box, Color(GOLD, 0.9), false, 2.0)
	var color := CREAM if picked else GREY
	var line := box.size.y / 2.0 + 7.0
	if id == "":
		_write("Leave it empty" if things.size() > 1 else "Nothing yet", box.position + Vector2(84, line), 19, color)
		return
	_draw_icon(id, box.position + Vector2(40, box.size.y / 2.0), minf(box.size.y / 56.0, 0.85))
	_write(Gear.find(id).name, box.position + Vector2(84, line), 20, color)
	if player.slots[spots[spot][0]].has(id):
		_write("packed", box.position + Vector2(346, line), 16, GOLD)


func _draw_icon(id: String, middle: Vector2, big := 0.85) -> void:
	draw_set_transform(middle, 0.0, Vector2(big, big))
	GearArt.draw_icon(self, id, Vector2.ZERO, time)
	draw_set_transform(Vector2.ZERO)


## The things Wick has found that need no slot.
func _found() -> String:
	var found: Array[String] = []
	if player.can_dash:
		found.append("Dash")
	if player.can_double_jump:
		found.append("Double jump")
	if player.can_cast:
		found.append("Fox Fire" if player.gear.has("fox_fire") else "Blue Fire" if player.gear.has("blue_fire") else "Flare")
	if player.can_swim > 0:
		found.append("Swimming")
	if player.can_rope > 0:
		found.append("Wick Rope")
	if player.can_breathe > 0:
		found.append("Fire Breath")
	if player.can_slam > 0:
		found.append("Magma Slam")
	if player.can_gate > 0:
		found.append("Firegate")
	var flames := 0
	for item in Gear.ITEMS:
		if item.name == "Keeper's Flame" and player.gear.has(item.id):
			flames += 1
	if flames > 0:
		found.append("%d Keeper's Flame%s" % [flames, "s" if flames > 1 else ""])
	for kind: String in player.pieces:
		if player.pieces[kind] > 0:
			found.append("%d %s" % [player.pieces[kind], kind])
	return "Always with you:  " + ",  ".join(found) if not found.is_empty() else ""


func _write(words: String, where: Vector2, big: int, color: Color, width := -1.0) -> void:
	draw_string(get_theme_default_font(), where, words, HORIZONTAL_ALIGNMENT_LEFT if width < 0.0 else HORIZONTAL_ALIGNMENT_CENTER, width, big, color)
