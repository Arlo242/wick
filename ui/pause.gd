extends ColorRect
## The pause screen. Up and down choose, left and right change the volume.
## The mouse works too. The keys are on their own page, to keep this one tidy.

const WIDTH := 520.0
const ROW := 54.0
const GOLD := Color(1, 0.76, 0.4)
const CREAM := Color(1, 0.95, 0.86)
const GREY := Color(0.72, 0.66, 0.76)

## What each page is called and what you can choose on it.
const PAGES := {
	"menu": ["Paused", ["Keep playing", "Music", "Sounds", "Controls", "Start again"]],
	"controls": ["Controls", ["Back"]],
	"sure": ["Start again?", ["No, keep my game", "Yes, erase my save"]],
}

var page := "menu"
var choice := 0
var time := 0.0
var closing := false


func _process(delta: float) -> void:
	if visible:
		time += delta
		queue_redraw()


## Returns true if the pause screen used this button press.
func use_input(event: InputEvent) -> bool:
	if closing:
		return true
	if not visible:
		if event.is_action_pressed("pause") and not get_tree().paused:
			get_tree().paused = true
			_go_to("menu")
			show()
			return true
		return false
	if event is InputEventMouse:
		_use_mouse(event)
	elif event.is_echo() or event is InputEventJoypadMotion and not _just_pushed(event):
		pass
	elif event.is_action_pressed("pause"):
		if page == "menu":
			_close()
		else:
			_go_to("menu")
	elif event.is_action_pressed("restart"):
		# R is a shortcut: once to ask, twice to say yes
		if page == "sure":
			_restart()
		else:
			_go_to("sure")
	elif event.is_action_pressed("aim_up"):
		_move(-1)
	elif event.is_action_pressed("aim_down"):
		_move(1)
	elif event.is_action_pressed("move_left"):
		_change_volume(-1)
	elif event.is_action_pressed("move_right"):
		_change_volume(1)
	elif event.is_action_pressed("jump") or event.is_action_pressed("attack") \
			or event.is_action_pressed("ui_accept") or event.is_action_pressed("talk"):
		_choose()
	return true


## A stick sends lots of small moves. Only the first push counts.
func _just_pushed(event: InputEvent) -> bool:
	for action in ["aim_up", "aim_down", "move_left", "move_right"]:
		if event.is_action_pressed(action) and Input.is_action_just_pressed(action):
			return true
	return false


func _use_mouse(event: InputEventMouse) -> void:
	for i in PAGES[page][1].size():
		if not _row(i).has_point(event.position):
			continue
		choice = i
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if _is_volume(i):
				# Click a dot to set the volume to it
				var dot := clampi(roundi((event.position.x - _dot(i, 0).x) / 20.0) + 1, 0, 10)
				_change_volume(dot - _volume(i))
			else:
				_choose()


func _go_to(new_page: String) -> void:
	# Coming back to the menu, stay on the thing you had picked
	choice = maxi(PAGES.menu[1].find({"controls": "Controls", "sure": "Start again"}.get(page, "")), 0) if new_page == "menu" else 0
	if not visible:
		choice = 0
	page = new_page
	Sfx.play("talk")


func _move(step: int) -> void:
	choice = posmod(choice + step, PAGES[page][1].size())
	Sfx.play("talk")


func _choose() -> void:
	match PAGES[page][1][choice]:
		"Keep playing":
			_close()
		"Controls":
			_go_to("controls")
		"Start again":
			_go_to("sure")
		"Back", "No, keep my game":
			_go_to("menu")
		"Yes, erase my save":
			_restart()


func _close() -> void:
	hide()
	# Wait a moment, so the button that closed this doesn't also make Wick jump
	closing = true
	for i in 2:
		await get_tree().physics_frame
	closing = false
	get_tree().paused = false


func _restart() -> void:
	await _close()
	get_tree().get_first_node_in_group("main").restart()


func _is_volume(i: int) -> bool:
	return page == "menu" and (i == 1 or i == 2)


func _volume(i: int) -> int:
	return Music.music_volume if i == 1 else Music.sound_volume


func _change_volume(by: int) -> void:
	if not _is_volume(choice):
		return
	if choice == 1:
		Music.change_music_volume(by)
	else:
		Music.change_sound_volume(by)
		Sfx.play("clink")


## Every key, as [what it does, keys]. Things Wick hasn't found yet stay secret.
func _keys() -> Array:
	var player := get_tree().get_first_node_in_group("player")
	var cost := "   (%d embers)" % player.embers_to_heal
	var keys := [
		["Move", "Arrow keys, or A and D"],
		["Jump", "Space or Z" + ("   (again in the air)" if player.can_double_jump else "")],
		["Swing", "X, J or left click"],
		["Aim a swing", "Hold up or down"],
		["Heal", "Hold F or C" + cost],
	]
	if player.slots.side[0] != "":
		keys.append(["Switch weapon", "Q"])
	if player.wall_jumps > 0:
		keys.append(["Wall jump", "Push against a wall, then jump"])
	if player.can_dash:
		keys.append(["Dash", "V, K or right click"])
	if player.can_slam > 0:
		keys.append(["Magma Slam", "In the air, hold down and dash"])
	if player.can_gate > 0:
		keys.append(["Firegate", "T at a lit lantern"])
	if player.can_cast:
		keys.append(["Flare", "E, L or B" + cost])
	if player.can_swim > 0:
		keys.append(["Swim", "Arrow keys or WASD, jump to leap out"])
	if player.can_rope > 0:
		keys.append(["Swing on a rope", "Hold R near a hook, let go to fly"])
	if player.glides > 0:
		keys.append(["Glide", "Hold jump while you fall"])
	if player.can_breathe > 0:
		keys.append(["Fire Breath", "Hold G   (uses up embers)"])
	keys.append(["Talk, or rest", "E or Enter"])
	keys.append(["Map", "M or Tab"])
	return keys


## The box in the middle of the screen.
func _box() -> Rect2:
	var wide := WIDTH
	var high: float = 150.0 + PAGES[page][1].size() * ROW
	if page == "controls":
		wide = 680.0
		high += _keys().size() * 36.0 + 14.0
	elif page == "sure":
		high += 44.0
	return Rect2((size - Vector2(wide, high)) * 0.5, Vector2(wide, high))


func _row(i: int) -> Rect2:
	var box := _box()
	var last: int = PAGES[page][1].size()
	return Rect2(box.position.x + 40, box.end.y - 44 - (last - i) * ROW, box.size.x - 80, ROW - 6)


func _dot(i: int, number: int) -> Vector2:
	var row := _row(i)
	return Vector2(row.end.x - 202 + number * 20, row.get_center().y)


func _draw() -> void:
	var box := _box()
	draw_rect(box, Color(0.07, 0.05, 0.1, 0.97))
	draw_rect(box, Color(GOLD, 0.55), false, 2.0)
	_write(PAGES[page][0], Vector2(box.position.x, box.position.y + 58), 36, GOLD, box.size.x)
	draw_line(Vector2(box.get_center().x - 60, box.position.y + 78), Vector2(box.get_center().x + 60, box.position.y + 78), Color(GOLD, 0.4), 2.0)
	if page == "controls":
		var y := box.position.y + 120
		for key in _keys():
			_write(key[0], Vector2(box.position.x + 60, y), 21, GREY)
			_write(key[1], Vector2(box.position.x + 250, y), 21, CREAM)
			y += 36.0
	elif page == "sure":
		_write("This erases your saved game for good.", Vector2(box.position.x, box.position.y + 118), 21, CREAM, box.size.x)
	for i in PAGES[page][1].size():
		_draw_row(i)
	_write("Up / Down: choose      Space: pick      Esc: back" if page != "menu" else "Up / Down: choose      Left / Right: volume      Space: pick",
		Vector2(0, box.end.y + 34), 17, GREY, size.x)


func _draw_row(i: int) -> void:
	var row := _row(i)
	var picked := i == choice
	var words: String = PAGES[page][1][i]
	var color := CREAM if picked else GREY
	var line := row.get_center().y + 9
	if picked:
		draw_rect(row, Color(GOLD, 0.13))
		_flame(Vector2(row.position.x + 20, row.get_center().y + 8))
	if not _is_volume(i):
		_write(words, Vector2(row.position.x, line), 25, color, row.size.x)
		return
	_write(words, Vector2(row.position.x + 46, line), 25, color)
	for number in 10:
		if number < _volume(i):
			draw_circle(_dot(i, number), 6.5, GOLD if picked else Color(GOLD, 0.6))
		else:
			draw_circle(_dot(i, number), 3.0, Color(GREY, 0.5))


## A little candle flame that shows what is picked.
func _flame(foot: Vector2) -> void:
	var sway := sin(time * 5.0) * 1.5
	for part in [[7.0, 22.0, Color(1, 0.55, 0.2)], [4.0, 12.0, Color(1, 0.9, 0.55)]]:
		draw_circle(foot, part[0], part[2])
		draw_colored_polygon(PackedVector2Array([foot + Vector2(-part[0], -1), foot + Vector2(sway, -part[1]), foot + Vector2(part[0], -1)]), part[2])


## Writes words. Give it a width to put them in the middle of it.
func _write(words: String, spot: Vector2, big: int, color: Color, width := -1.0) -> void:
	var where := HORIZONTAL_ALIGNMENT_LEFT if width < 0.0 else HORIZONTAL_ALIGNMENT_CENTER
	draw_string(get_theme_default_font(), spot, words, where, width, big, color)
