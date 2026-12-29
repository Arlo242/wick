extends Node2D
## Sticks to an enemy that heard a grabbing book shriek. Until it wears off,
## the enemy knows where Wick is from anywhere in the room.

const FAR := 5000.0

var left := 9.0
var time := 0.0
var before := {}    # how far the enemy could see until now


func _ready() -> void:
	z_index = 8
	var enemy := get_parent()
	for sense in ["sees_from", "wakes_from", "forgets_from"]:
		if sense in enemy:
			before[sense] = enemy.get(sense)
			enemy.set(sense, FAR)
	var player := get_tree().get_first_node_in_group("player")
	if player and "facing" in enemy:
		var side := signf(player.global_position.x - enemy.global_position.x)
		if side != 0.0:
			enemy.facing = side
	if enemy.has_method("_wake") and enemy.get("harmless"):
		enemy._wake()


func _process(delta: float) -> void:
	time += delta
	left -= delta
	if left <= 0.0 or get_parent().dead:
		for sense: String in before:
			get_parent().set(sense, before[sense])
		queue_free()
	queue_redraw()


## A "!" that pops up over its head.
func _draw() -> void:
	var pop := minf(time * 7.0, 1.0) * (1.0 + maxf(0.35 - time, 0.0))
	var alpha := clampf(minf(left, 2.6 - time), 0.0, 1.0)
	if alpha <= 0.0:
		return
	draw_set_transform(Vector2(0, -78), 0.0, Vector2(pop, pop))
	for layer in [[4.0, Color(0.12, 0.05, 0.1, alpha)], [0.0, Color(1.0, 0.35, 0.25, alpha)]]:
		var more: float = layer[0]
		draw_colored_polygon(PackedVector2Array([Vector2(-6 - more, -20 - more), Vector2(6 + more, -20 - more), Vector2(3 + more, 4 + more), Vector2(-3 - more, 4 + more)]), layer[1])
		draw_circle(Vector2(0, 13), 4.5 + more, layer[1])
