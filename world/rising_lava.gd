extends Node2D
## Lava that climbs after Wick. It starts when he begins to climb, and if it
## catches him it costs one flame and sinks back down a little.
## Its position is the top-left corner of where it starts.

const Water := preload("res://world/water.gd")

@export var size := Vector2(1400, 3000)
## How fast it climbs. Wick jumps up about 120 each second.
@export var speed := 72.0
## It wakes up when Wick is higher than this.
@export var wakes_above := 2250.0
## It stops here, so the top is safe.
@export var stops_at := 700.0
## It never falls further behind than this.
@export var furthest := 620.0

var awake := false
var lava: Area2D


func _ready() -> void:
	z_index = 5
	lava = Area2D.new()
	lava.set_script(Water)
	lava.lava = true
	lava.calm = false
	lava.size = size
	add_child(lava)
	lava.body_entered.connect(_on_caught)


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null or player.frozen or player.dead:
		return
	if not awake:
		if player.global_position.y < wakes_above and player.is_on_floor():
			awake = true
			Sfx.play("roar")
			get_tree().call_group("main", "add_shake", 12.0)
		return
	position.y = maxf(minf(position.y - speed * delta, player.global_position.y + furthest), stops_at)


## Water.gd has already put Wick back on the last safe ledge.
func _on_caught(player: Node2D) -> void:
	position.y = maxf(position.y, player.last_safe_spot.y + 380.0)
