extends ColorRect
## The list of lanterns Wick can travel to by Firegate. It opens when he uses
## a lantern that already has a gate. The mouse works too.

const GOLD := Color(1, 0.76, 0.4)
const CREAM := Color(1, 0.95, 0.86)
const GREY := Color(0.72, 0.66, 0.76)
const BOX := Rect2(360, 60, 560, 580)

var player: Node2D
var main: Node
var places: Array[String] = []   # the rooms, as paths
var names: Array[String] = []
var choice := 0
var time := 0.0
var closing := false


func start() -> void:
	main = get_tree().get_first_node_in_group("main")
	player = main.player
	player.frozen = true
	places.clear()
	names.clear()
	var open: Array[String] = main.firegates()
	# In the same order as on the map, so the list doesn't jump around
	for room_name: String in $"../Map".ROOMS:
		var path := "res://rooms/%s.tscn" % room_name
		if path in open and path != main.room_path:
			places.append(path)
			names.append($"../Map"._picture(room_name).title)
	choice = 0
	Sfx.play("talk")
	show()


func _process(delta: float) -> void:
	if visible:
		time += delta
		queue_redraw()


## Returns true if the list used this button press.
func use_input(event: InputEvent) -> bool:
	if closing:
		return true
	if not visible:
		return false
	if event is InputEventMouse:
		for i in places.size():
			if _row(i).has_point(event.position):
				choice = i
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
					_go()
	elif event.is_echo():
		pass
	elif event.is_action_pressed("pause"):
		_close()
	elif event.is_action_pressed("aim_up"):
		_move(-1)
	elif event.is_action_pressed("aim_down"):
		_move(1)
	elif event.is_action_pressed("jump") or event.is_action_pressed("attack") or event.is_action_pressed("ui_accept") \
			or event.is_action_pressed("talk") or event.is_action_pressed("firegate"):
		_go()
	return true


func _move(step: int) -> void:
	if not places.is_empty():
		choice = posmod(choice + step, places.size())
		Sfx.play("talk")


func _go() -> void:
	if places.is_empty():
		_close()
		return
	hide()
	main.travel_by_fire(places[choice])


func _close() -> void:
	hide()
	# Wait a moment, so the button that closed this doesn't also make Wick jump
	closing = true
	for i in 2:
		await get_tree().physics_frame
	closing = false
	if not main.busy:
		player.frozen = false


func _row(i: int) -> Rect2:
	var high := minf(48.0, 420.0 / maxi(places.size(), 1))
	return Rect2(BOX.position + Vector2(36, 88 + i * high), Vector2(BOX.size.x - 72.0, high - 4.0))


func _draw() -> void:
	draw_rect(BOX, Color(0.09, 0.04, 0.07, 0.97))
	draw_rect(BOX, Color(1.0, 0.5, 0.2, 0.7), false, 2.0)
	_write("Firegate", BOX.position + Vector2(36, 56), 34, GOLD)
	if places.is_empty():
		_write("No other gates are open yet.", BOX.position + Vector2(36, 130), 22, CREAM)
		_write("Press T at another lit lantern to open one there.", BOX.position + Vector2(36, 164), 18, GREY)
	for i in places.size():
		var box := _row(i)
		var line := box.position + Vector2(56, box.size.y / 2.0 + 7.0)
		if i == choice:
			draw_rect(box, Color(1.0, 0.5, 0.2, 0.18))
			draw_rect(box, Color(GOLD, 0.9), false, 2.0)
		_draw_ring(box.position + Vector2(28, box.size.y / 2.0), box.size.y * 0.27, i == choice)
		_write(names[i], line, 21, CREAM if i == choice else GREY)
	_write("Esc: leave" if places.is_empty() else "Up / Down: choose      Space: go there      Esc: leave",
		Vector2(0, BOX.end.y + 32), 17, GREY, size.x)


func _draw_ring(middle: Vector2, big: float, picked: bool) -> void:
	draw_arc(middle, big, 0, TAU, 24, Color(1.0, 0.42, 0.15) if picked else Color(0.6, 0.3, 0.2), 3.0)
	if picked:
		for i in 8:
			draw_circle(middle + Vector2.from_angle(TAU * i / 8.0 + time * 2.0) * big, 2.5, Color(1.0, 0.85, 0.4))


func _write(words: String, where: Vector2, big: int, color: Color, width := -1.0) -> void:
	draw_string(get_theme_default_font(), where, words, HORIZONTAL_ALIGNMENT_LEFT if width < 0.0 else HORIZONTAL_ALIGNMENT_CENTER, width, big, color)
