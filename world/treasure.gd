@tool
extends Area2D
## Gear or a new move lying around in the cave. Pick which one in the Inspector.
## It is gone once Wick owns it.

const Gear := preload("res://player/gear.gd")
const GearArt := preload("res://player/gear_art.gd")

@export_enum("lucky_button", "thimble", "moth_ribbon", "jelly_bell", "petal_shoes", "gear_claws", "tool_belt", "warm_coal", "ember_ring", "storm_staff", "ice_staff", "wind_staff", "fire_staff", "wick_rope", "bookmark", "paper_wings", "book_armor", "quill", "air_bubble", "fish_fin", "pearl", "shell_armor", "trident", "magma_heart", "magma_slam", "heavy_boots", "moss_cloak", "echo_crystal") var holds := "lucky_button"

## If this is set, it stays hidden until that is done in this room, like "boss".
@export var waits_for := ""

var time := 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	body_entered.connect(_on_body_entered)
	var player := get_tree().get_first_node_in_group("player")
	if player and player.gear.has(holds):
		queue_free()
	elif waits_for != "" and not get_tree().get_first_node_in_group("main").is_finished(waits_for):
		hide()
		monitoring = false
		add_to_group("gates")


func open_for(what: String) -> void:
	if what == waits_for:
		show()
		set_deferred("monitoring", true)


func close_up() -> void:
	pass


func _on_body_entered(player: Node2D) -> void:
	var item := Gear.find(holds)
	player.get_gear(item)
	Sfx.play("lantern")
	get_tree().call_group("hud", "show_message", "You found the %s!\n%s%s" % [item.name, item.about, "" if item.has("always_on") else "\nPut it on at a lit lantern."])
	queue_free()


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	# A small cushion of wax, with the accessory floating over it
	draw_colored_polygon(PackedVector2Array([Vector2(-26, 0), Vector2(-21, -10), Vector2(21, -10), Vector2(26, 0)]), Color(0.66, 0.42, 0.45))
	draw_line(Vector2(-20, -10), Vector2(20, -10), Color(0.95, 0.72, 0.6), 4.0)
	var middle := Vector2(0, -44 + sin(time * 2.0) * 4.0)
	draw_circle(middle, 30.0, Color(1, 0.8, 0.45, 0.1 + 0.04 * sin(time * 3.0)))
	GearArt.draw_icon(self, holds, middle, time)
	for i in 3:
		var turn := time * 1.2 + i * TAU / 3.0
		draw_circle(middle + Vector2(cos(turn) * 32.0, sin(turn) * 12.0), 2.0, Color(1, 0.93, 0.7, 0.8))
