extends Node2D
## Runs the whole game: loads rooms, moves the player between them,
## and handles saving, dying and restarting. The game is only saved at lanterns.

const SAVE_FILE := "user://wick.save"

@export_file("*.tscn") var first_room := "res://rooms/room_1.tscn"
@export var first_entry := "Start"

var progress := {}  # what has been done so far, such as lanterns lit
var pins := []      # torches stuck in the map: which room, and where
var room: Node2D
var room_path := ""
var saved_room := ""   # where Wick wakes up: the last lantern used
var saved_entry := ""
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
	saved_room = first_room
	saved_entry = first_entry
	_load_game()
	_put_player_in_room(saved_room, saved_entry)
	hud.fade_from_black()


func _process(delta: float) -> void:
	camera.position = player.position + Vector2(player.facing * 60.0, -60.0)
	if player.position.y > room.room_size.y + 200.0:
		player.place_at(player.last_safe_spot)  # fell out of the room somehow
	if player.swimming():
		player.position.y = minf(player.position.y, room.room_size.y - 4.0)
	if player.position.y < 10.0:
		# No climbing out over the edge of a room
		player.position.x = clampf(player.position.x, 20.0, room.room_size.x - 20.0)
	shake = move_toward(shake, 0.0, delta * 30.0)
	camera.offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))


## Starts the whole game again and erases the save. The pause screen and the
## ending call this.
func restart() -> void:
	if busy:
		return
	progress.clear()
	pins.clear()
	saved_room = first_room
	saved_entry = first_entry
	if FileAccess.file_exists(SAVE_FILE):
		DirAccess.remove_absolute(SAVE_FILE)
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
	player.add_beads(beads + player.extra_beads)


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
	var saved := save_at_lantern()
	if not is_the_end:
		message += "\nGame saved." if saved else "\nThe game could not be saved."
	else:
		Music.play("ending")
	hud.show_message(message, is_the_end)


## Remembers everything in a file, so the game can be closed. Only lanterns
## call this. Returns false if the file could not be written.
func save_at_lantern() -> bool:
	saved_room = room_path
	saved_entry = "Lantern"
	var file := FileAccess.open(SAVE_FILE, FileAccess.WRITE)
	if file == null:
		return false
	file.store_var({"room": saved_room, "progress": progress, "pins": pins, "player": player.things_to_save()})
	return true


## Every room with an open Firegate at its lantern.
func firegates() -> Array[String]:
	var rooms: Array[String] = []
	for key: String in progress:
		if key.ends_with(":firegate"):
			rooms.append(key.trim_suffix(":firegate"))
	return rooms


## Steps through a Firegate, and out of the one in another room.
func travel_by_fire(path: String) -> void:
	if busy:
		return
	Sfx.play("flare")
	add_shake(5.0)
	await change_room(path, "Lantern")
	room.get_node("Lantern").arrive()
	save_at_lantern()


func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_FILE):
		return
	var file := FileAccess.open(SAVE_FILE, FileAccess.READ)
	var saved: Variant = file.get_var() if file and file.get_length() > 4 else null
	if not saved is Dictionary or not saved.has_all(["room", "progress", "player"]) or not ResourceLoader.exists(saved.room):
		return  # a broken save: start from the beginning
	saved_room = saved.room
	saved_entry = "Lantern"
	# The crossroads and the crystals used to be before the golem. Without the
	# Flare, Wick would be stuck there now, so he wakes up at the first lantern.
	if saved_room in ["res://rooms/crossroads.tscn", "res://rooms/crystal_1.tscn"] and not saved.player.can_cast:
		saved_room = "res://rooms/room_2.tscn"
	progress = saved.progress
	pins = saved.get("pins", [])
	player.use_saved(saved.player)


func _put_player_in_room(path: String, entry: String) -> void:
	if room:
		remove_child(room)
		room.queue_free()
	room_path = path
	progress[path + ":visited"] = true  # so it shows on the map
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
	Music.play(room.theme)


func _on_player_died() -> void:
	add_shake(10.0)
	await get_tree().create_timer(0.9).timeout
	while busy:
		await get_tree().process_frame
	if not player.dead:
		return  # R was pressed in the meantime
	player.refill()
	change_room(saved_room, saved_entry)  # wake up at the last lantern
