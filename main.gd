extends Node2D
## Runs the whole game: loads rooms, moves the player between them,
## and handles dying, pausing and restarting.

@export_file("*.tscn") var first_room := "res://rooms/room_1.tscn"
@export var first_entry := "Start"

var progress := {}  # what has been done so far, such as lanterns lit
var room: Node2D
var room_path := ""
var entry_name := ""
var busy := false
var shake := 0.0

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera
@onready var hud: CanvasLayer = $HUD


func _ready() -> void:
	add_to_group("main")
	player.health_changed.connect(hud.show_health)
	player.embers_changed.connect(hud.show_embers)
	player.beads_changed.connect(hud.show_beads)
	player.died.connect(_on_player_died)
	hud.show_health(player.health, player.max_health)
	hud.show_embers(player.embers, player.max_embers)
	_put_player_in_room(first_room, first_entry)
	hud.fade_from_black()


func _process(delta: float) -> void:
	camera.position = player.position + Vector2(player.facing * 60.0, -60.0)
	if player.position.y > room.room_size.y + 200.0:
		player.place_at(player.last_safe_spot)  # fell out of the room somehow
	shake = move_toward(shake, 0.0, delta * 30.0)
	camera.offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))


## Starts the whole game again. The pause screen and the ending call this.
func restart() -> void:
	if busy:
		return
	progress.clear()
	player.new_game()
	change_room(first_room, first_entry)


## Remembers that something in this room is done, and opens gates waiting for it.
func finish(what: String) -> void:
	progress[room_path + ":" + what] = true
	get_tree().call_group("gates", "open_for", what)


func is_finished(what: String) -> bool:
	return progress.has(room_path + ":" + what)


## Enemies call this when they are beaten. The first time pays in full. If the
## same enemy comes back, it only drops half as many beads.
func enemy_beaten(enemy: Node) -> void:
	var beads: int = enemy.beads
	if is_finished("beat " + enemy.name):
		beads = maxi(int(beads / 2.0), 1)
	finish("beat " + enemy.name)
	player.add_beads(beads)


## Doors call this. "entry" is the name of a Marker2D inside the new room.
func change_room(path: String, entry: String) -> void:
	if busy:
		return
	busy = true
	player.frozen = true
	await hud.fade_to_black()
	_put_player_in_room(path, entry)
	# Wait until the new room's doors and water have noticed where Wick really is.
	for i in 4:
		await get_tree().physics_frame
	player.frozen = false
	busy = false
	hud.fade_from_black()


## For things that should disappear when Wick leaves the room, like spells.
func add_to_room(thing: Node) -> void:
	room.add_child(thing)


func add_shake(amount: float) -> void:
	shake = maxf(shake, amount)


## Freezes the action for a split second so hits feel heavy.
func hit_pause(seconds: float) -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(seconds, true, false, true).timeout
	Engine.time_scale = 1.0


func lantern_lit(message: String, is_the_end: bool) -> void:
	add_shake(8.0)
	player.refill()
	finish("lantern")
	hud.show_message(message, is_the_end)


func _put_player_in_room(path: String, entry: String) -> void:
	if room:
		remove_child(room)
		room.queue_free()
	room_path = path
	entry_name = entry
	room = load(path).instantiate()
	player.place_at(room.get_node(entry).position)
	add_child(room)
	move_child(room, 0)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(room.room_size.x)
	camera.limit_bottom = int(room.room_size.y)
	camera.position = player.position
	camera.reset_smoothing()
	hud.clear_room_messages()
	hud.show_title(room.title)


func _on_player_died() -> void:
	add_shake(10.0)
	await get_tree().create_timer(0.9).timeout
	while busy:
		await get_tree().process_frame
	if not player.dead:
		return  # R was pressed in the meantime
	player.refill()
	change_room(room_path, entry_name)
