extends ColorRect
## The map screen. Press M to open and close it. The game waits meanwhile.
## A room is drawn once Wick has been in it. Doors he has seen but not used
## lead to a "?". The picture of each room is made from its own blocks, so if
## you change a room, the map changes too. X or a click sticks a torch in the
## map to mark a place, or takes it out again.

## Where each room sits on the map: the spot of its top-left corner, in the
## same pixels the rooms use. A new room has to be added here to show up.
const ROOMS := {
	"room_1": Vector2(0, 0),
	"room_2": Vector2(3080, -760),
	"room_3": Vector2(5075, -1080),
	"room_4": Vector2(8555, -1290),
	"room_5": Vector2(12235, -1520),
	"room_6": Vector2(16015, -1620),
	"room_7": Vector2(18200, -1660),
	"crossroads": Vector2(21185, -1640),
	"room_8": Vector2(23365, -2220),
	"garden_1": Vector2(23365, 340),
	"room_9": Vector2(25180, -3765),
	"crystal_1": Vector2(26955, -2260),
	"garden_2": Vector2(26645, -140),
	"crystal_2": Vector2(30435, -2460),
	"room_12": Vector2(24665, -940),
	"mountain_1": Vector2(33715, -3400),
	"mountain_2": Vector2(37495, -4100),
	"mountain_3": Vector2(40775, -5050),
	"room_10": Vector2(40775, -3700),
	"room_11": Vector2(43655, -4080),
	"room_13": Vector2(47175, -4320),
	"ice_den": Vector2(26965, -3420),
	"wind_den": Vector2(38915, -5400),
	"fire_den": Vector2(43275, -2110),
	"library_1": Vector2(17905, -400),
	"library_2": Vector2(15425, -200),
	"library_3": Vector2(12545, 50),
	"volcano_1": Vector2(37075, -600),
	"volcano_2": Vector2(40175, -600),
	"worm_den": Vector2(35200, 100),
	"emberhold": Vector2(43275, -920),
	"volcano_3": Vector2(47975, -2240),
	"city_1": Vector2(9665, 310),
	"city_2": Vector2(6585, 310),
	"city_3": Vector2(4105, 1300),
}
## Rooms that stay secret: no "?" gives them away.
const SECRET := ["room_9"]

## The color of a room on the map, by its theme.
const COLORS := {
	"moss": Color(0.45, 0.55, 0.75), "silk": Color(0.66, 0.5, 0.85), "crystal": Color(0.45, 0.7, 1.0),
	"glow": Color(0.3, 0.72, 0.66), "coral": Color(0.85, 0.5, 0.72), "stone": Color(0.6, 0.62, 0.72),
	"village": Color(0.95, 0.65, 0.45), "frost": Color(0.55, 0.82, 0.98), "spirit": Color(0.72, 0.5, 0.95),
	"ember": Color(0.95, 0.52, 0.32), "garden": Color(0.45, 0.8, 0.45), "mountain": Color(0.78, 0.84, 1.0),
	"embertown": Color(1.0, 0.66, 0.3),
	"volcano": Color(0.92, 0.36, 0.2),
	"drowned": Color(0.35, 0.65, 0.72),
	"library": Color(0.82, 0.62, 0.42),
}
const CLOSE := 0.078       # how big rooms are drawn
const MOST_PINS := 30
const FAR := 0.0225        # small enough to see the whole cave
const Block := preload("res://world/block.gd")
const Water := preload("res://world/water.gd")
const Door := preload("res://world/door.gd")

var been := {}             # rooms Wick has been in
var seen := {}             # rooms he has only seen a door to
var pictures := {}         # what each room looks like, read from its scene
var look := Vector2.ZERO   # the middle of the screen, in map pixels
var zoom := CLOSE
var far := false
var time := 0.0
var main: Node


## Returns true if the map used this button press.
func use_input(event: InputEvent) -> bool:
	if event.is_echo():
		return visible
	if visible:
		if event.is_action_pressed("map") or event.is_action_pressed("pause"):
			_close()
		elif event is InputEventMouseButton:
			if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				_use_pin(_on_map(event.position))
		elif event.is_action_pressed("attack") and not far:
			_use_pin(look)
		elif event.is_action_pressed("jump"):
			far = not far
			if not far:
				look = _wick()
			Sfx.play("talk")
		return true
	if event.is_action_pressed("map") and not get_tree().paused:
		main = get_tree().get_first_node_in_group("main")
		if not main.busy and not main.player.dead:
			_open()
		return true
	return false


func _open() -> void:
	been.clear()
	seen.clear()
	# Everything done in a room is remembered as "room:what"
	for key: String in main.progress:
		var room_name := key.left(key.rfind(":")).get_file().get_basename()
		if ROOMS.has(room_name):
			been[room_name] = true
	for room_name: String in been:
		for door in _picture(room_name).doors:
			if ROOMS.has(door.to) and not been.has(door.to) and not door.to in SECRET:
				seen[door.to] = true
	far = false
	zoom = CLOSE
	look = _wick()
	get_tree().paused = true
	show()
	Sfx.play("talk")


func _close() -> void:
	hide()
	get_tree().paused = false
	Sfx.play("talk")


## Where Wick is on the map.
func _wick() -> Vector2:
	var here: String = main.room_path.get_file().get_basename()
	return ROOMS.get(here, Vector2.ZERO) + main.player.position + Vector2(0, -30)


## Reads a room's scene without starting it: its size, blocks, water, doors
## and lantern.
func _picture(room_name: String) -> Dictionary:
	if pictures.has(room_name):
		return pictures[room_name]
	var picture := {"title": "", "size": Vector2(1280, 720), "theme": "moss", "blocks": [], "water": [], "lava": [], "doors": [], "lanterns": [], "secrets": []}
	var scene: SceneState = load("res://rooms/%s.tscn" % room_name).get_state()
	for i in scene.get_node_count():
		var has := {}
		for j in scene.get_node_property_count(i):
			has[scene.get_node_property_name(i, j)] = scene.get_node_property_value(i, j)
		var spot: Vector2 = has.get(&"position", Vector2.ZERO)
		if i == 0:
			picture.title = has.get(&"title", "")
			picture.size = has.get(&"room_size", picture.size)
			picture.theme = has.get(&"theme", "moss")
		elif has.get(&"script") == Block:
			picture.blocks.append(Rect2(spot, has.get(&"size", Vector2(200, 40))))
		elif has.get(&"script") == Water:
			picture["lava" if has.get(&"lava", false) else "water"].append(Rect2(spot, has.get(&"size", Vector2(200, 100))))
		elif has.has(&"cover_size"):  # a weak wall: hides its secret here too
			picture.secrets.append({"name": String(scene.get_node_name(i)), "box": Rect2(has[&"cover_from"], has[&"cover_size"])})
		elif has.get(&"script") == Door:
			picture.doors.append({"to": has[&"goes_to"].get_file().get_basename(), "spot": spot + Vector2(20, 90)})
		elif scene.get_node_instance(i) and scene.get_node_instance(i).resource_path.ends_with("lantern.tscn"):
			picture.lanterns.append(spot)
	pictures[room_name] = picture
	return picture


func _process(delta: float) -> void:
	if not visible:
		return
	time += delta
	zoom = lerpf(zoom, FAR if far else CLOSE, minf(delta * 12.0, 1.0))
	if far:
		look = look.lerp(_middle(), minf(delta * 12.0, 1.0))
	else:
		look += Input.get_vector("move_left", "move_right", "aim_up", "aim_down") * delta * 9000.0
		var edges := _edges()
		look = look.clamp(edges.position, edges.end)
	queue_redraw()


## Sticks a torch in the map here. If there is one here already, takes it out.
func _use_pin(spot: Vector2) -> void:
	for pin in main.pins:
		if _pin_spot(pin).distance_to(spot) * zoom < 20.0:
			main.pins.erase(pin)
			Sfx.play("fizzle")
			return
	if main.pins.size() >= MOST_PINS or not _edges().grow(400.0).has_point(spot):
		Sfx.play("clink")
		return
	# Remembered from the nearest room, so it stays put if the map changes
	var nearest := ""
	var best := INF
	for room_name: String in been.keys() + seen.keys():
		var box := Rect2(ROOMS[room_name], _picture(room_name).size)
		var gap := spot.distance_to(spot.clamp(box.position, box.end))
		if gap < best:
			best = gap
			nearest = room_name
	main.pins.append({"room": nearest, "spot": spot - ROOMS[nearest]})
	Sfx.play("flare")


func _pin_spot(pin: Dictionary) -> Vector2:
	return ROOMS.get(pin.room, Vector2.ZERO) + pin.spot


## The box around everything that is drawn.
func _edges() -> Rect2:
	var edges := Rect2(_wick(), Vector2.ZERO)
	for room_name: String in been.keys() + seen.keys():
		edges = edges.merge(Rect2(ROOMS[room_name], _picture(room_name).size))
	return edges


func _middle() -> Vector2:
	return _edges().get_center()


func _on_screen(spot: Vector2) -> Vector2:
	return (spot - look) * zoom + size / 2.0 + Vector2(0, 10)


## The other way round: which place on the map is under this spot.
func _on_map(spot: Vector2) -> Vector2:
	return (spot - size / 2.0 - Vector2(0, 10)) / zoom + look


func _draw() -> void:
	if main == null:
		return
	var font := ThemeDB.fallback_font
	for room_name: String in been:
		_draw_tunnels(room_name)
	for room_name: String in seen:
		var unknown := Rect2(_on_screen(ROOMS[room_name]), _picture(room_name).size * zoom)
		draw_rect(unknown, Color(0.09, 0.08, 0.13))
		draw_rect(unknown, Color(0.42, 0.4, 0.5, 0.7), false, 1.5)
		var big := 18 if far else 30
		draw_string(font, unknown.get_center() + Vector2(-20, big * 0.36), "?", HORIZONTAL_ALIGNMENT_CENTER, 40, big, Color(0.7, 0.67, 0.78))
	for room_name: String in been:
		_draw_room(room_name)
	_draw_wick()
	for pin in main.pins:
		_draw_pin(_on_screen(_pin_spot(pin)))
	if not far:
		# The cross in the middle shows where X puts a torch
		var middle := _on_screen(look)
		for way in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			draw_line(middle + way * 6.0, middle + way * 15.0, Color(1, 1, 1, 0.75), 2.0)
	# The frame: a title above, and what the keys do below
	draw_rect(Rect2(0, 0, size.x, 66), Color(0.05, 0.04, 0.08, 0.92))
	draw_rect(Rect2(0, size.y - 50, size.x, 50), Color(0.05, 0.04, 0.08, 0.92))
	draw_string(font, Vector2(36, 45), "MAP", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1.0, 0.8, 0.45))
	var help := "Click: torch pin      Space: look closer      M: close" if far \
			else "Arrow keys: look around      X or click: torch pin      Space: see everything      M: close"
	draw_string(font, Vector2(0, size.y - 18), help, HORIZONTAL_ALIGNMENT_CENTER, size.x, 18, Color(0.75, 0.7, 0.8))


## A line from each door to the door on the other side.
func _draw_tunnels(room_name: String) -> void:
	for door in _picture(room_name).doors:
		if not been.has(door.to) and not seen.has(door.to):
			continue
		for back in _picture(door.to).doors:
			if back.to == room_name:
				var from := _on_screen(ROOMS[room_name] + door.spot)
				var to := _on_screen(ROOMS[door.to] + back.spot)
				draw_line(from, to, Color(0.55, 0.5, 0.62), 2.0 if far else 5.0)


func _draw_room(room_name: String) -> void:
	var picture := _picture(room_name)
	var color: Color = COLORS.get(picture.theme, Color(0.6, 0.6, 0.7))
	var here: bool = main.room_path.get_file().get_basename() == room_name
	var corner := _on_screen(ROOMS[room_name])
	var box := Rect2(corner, picture.size * zoom)
	draw_rect(box, color.darkened(0.78))
	for lava: Rect2 in picture.lava:
		draw_rect(Rect2(corner + lava.position * zoom, lava.size * zoom), Color(1.0, 0.5, 0.12, 0.9))
	for water: Rect2 in picture.water:
		draw_rect(Rect2(corner + water.position * zoom, water.size * zoom), Color(0.2, 0.5, 0.85, 0.8))
	for block: Rect2 in picture.blocks:
		draw_rect(Rect2(corner + block.position * zoom, (block.size * zoom).max(Vector2(1.5, 1.5))), color.darkened(0.25))
	for secret in picture.secrets:
		if not main.progress.has("res://rooms/%s.tscn:%s" % [room_name, secret.name]):
			draw_rect(Rect2(corner + secret.box.position * zoom, secret.box.size * zoom), color.darkened(0.25))
	draw_rect(box, Color(1.0, 0.85, 0.5) if here else color, false, 3.0 if here else 1.5)
	var lit: bool = main.progress.has("res://rooms/%s.tscn:lantern" % room_name)
	for lantern: Vector2 in picture.lanterns:
		if main.progress.has("res://rooms/%s.tscn:firegate" % room_name):
			_draw_gate(corner + lantern * zoom)
		_draw_lantern(corner + lantern * zoom, lit)
	if not far:
		var font := ThemeDB.fallback_font
		var middle := corner + Vector2(box.size.x / 2.0 - 150.0, -9)
		draw_string_outline(font, middle, picture.title, HORIZONTAL_ALIGNMENT_CENTER, 300, 16, 6, Color(0.05, 0.04, 0.08))
		draw_string(font, middle, picture.title, HORIZONTAL_ALIGNMENT_CENTER, 300, 16, color.lightened(0.45))


func _draw_lantern(foot: Vector2, lit: bool) -> void:
	var much := 0.6 if far else 1.0
	if lit:
		draw_circle(foot + Vector2(0, -9) * much, 13.0 * much, Color(1.0, 0.75, 0.3, 0.3))
	draw_rect(Rect2(foot + Vector2(-5, -15) * much, Vector2(10, 14) * much), Color(1.0, 0.82, 0.4) if lit else Color(0.28, 0.28, 0.38))
	draw_rect(Rect2(foot + Vector2(-5, -15) * much, Vector2(10, 14) * much), Color(0.08, 0.07, 0.12), false, 1.5)
	draw_line(foot + Vector2(-7, -16) * much, foot + Vector2(7, -16) * much, Color(0.75, 0.72, 0.85), 2.5 * much)


## A ring of fire around a lantern with an open Firegate.
func _draw_gate(foot: Vector2) -> void:
	var much := 0.6 if far else 1.0
	var middle := foot + Vector2(0, -9) * much
	draw_arc(middle, 17.0 * much, 0, TAU, 26, Color(1.0, 0.4, 0.15), 4.0 * much)
	for i in 8:
		var out := Vector2.from_angle(TAU * i / 8.0 + time * 0.6)
		draw_circle(middle + out * 18.0 * much, 2.6 * much, Color(1.0, 0.8, 0.35))


## A little burning torch. Its point marks the exact place.
func _draw_pin(point: Vector2) -> void:
	var much := 0.7 if far else 1.0
	var sway := sin(time * 8.0 + point.x) * 1.6
	draw_circle(point + Vector2(0, -27) * much, 14.0 * much, Color(1.0, 0.45, 0.2, 0.25))
	draw_colored_polygon(PackedVector2Array([point, point + Vector2(-4, -20) * much, point + Vector2(4, -20) * much]), Color(0.62, 0.4, 0.25))
	draw_line(point + Vector2(-5, -20) * much, point + Vector2(5, -20) * much, Color(0.85, 0.8, 0.85), 3.0 * much)
	draw_colored_polygon(PackedVector2Array([point + Vector2(-6, -22) * much, point + Vector2(-5, -30) * much, point + Vector2(sway, -42) * much,
		point + Vector2(5, -30) * much, point + Vector2(6, -22) * much]), Color(1.0, 0.38, 0.2))
	draw_colored_polygon(PackedVector2Array([point + Vector2(-3, -22) * much, point + Vector2(sway * 0.5, -34) * much, point + Vector2(3, -22) * much]), Color(1.0, 0.85, 0.4))


## A little candle with a bobbing flame.
func _draw_wick() -> void:
	var foot := _on_screen(_wick() + Vector2(0, 30))
	draw_arc(foot + Vector2(0, -10), 17.0 + sin(time * 4.0) * 3.0, 0, TAU, 28, Color(1.0, 0.85, 0.5, 0.8), 2.0)
	draw_rect(Rect2(foot + Vector2(-5, -13), Vector2(10, 13)), Color(0.1, 0.07, 0.12))
	draw_rect(Rect2(foot + Vector2(-4, -12), Vector2(8, 12)), Color(0.98, 0.93, 0.82))
	draw_circle(foot + Vector2(0, -17), 4.5, Color(1.0, 0.5, 0.15))
	draw_colored_polygon(PackedVector2Array([foot + Vector2(-4, -18), foot + Vector2(sin(time * 9.0) * 1.5, -28), foot + Vector2(4, -18)]), Color(1.0, 0.7, 0.25))
