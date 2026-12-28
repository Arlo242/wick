extends ColorRect
## The box at the top of the screen for talking and shopping.

const Gear := preload("res://player/gear.gd")

var lines: PackedStringArray = []
var line := 0
var shop_after := false
var shopping := false
var choice := 0
var remark := ""
var player: Node2D


func start(who: String, words: PackedStringArray, has_shop: bool) -> void:
	player = get_tree().get_first_node_in_group("player")
	player.frozen = true
	$Name.text = who
	lines = words
	line = 0
	shop_after = has_shop
	shopping = false
	show()
	_refresh()


func close() -> void:
	if not visible:
		return
	hide()
	# Wait a moment, so the button that closed this doesn't also make Wick jump
	for i in 2:
		await get_tree().physics_frame
	if not get_parent().get_parent().busy:
		player.frozen = false


## Returns true if the box used this button press.
func use_input(event: InputEvent) -> bool:
	if not visible or event.is_echo():
		return visible
	if event.is_action_pressed("pause"):
		close()
	elif shopping and event.is_action_pressed("aim_up"):
		_move(-1)
	elif shopping and event.is_action_pressed("aim_down"):
		_move(1)
	elif event.is_action_pressed("jump") or event.is_action_pressed("attack") or event.is_action_pressed("ui_accept") \
			or (not shopping and event.is_action_pressed("aim_up")):
		_next()
	return true


func _move(step: int) -> void:
	choice = posmod(choice + step, Gear.ITEMS.size() + 1)
	remark = ""
	Sfx.play("talk")
	_refresh()


func _next() -> void:
	if shopping:
		_buy()
		return
	line += 1
	if line < lines.size():
		Sfx.play("talk")
		_refresh()
	elif shop_after:
		shopping = true
		choice = 0
		remark = ""
		_refresh()
	else:
		close()


func _buy() -> void:
	if choice >= Gear.ITEMS.size():
		close()
		return
	var item: Dictionary = Gear.ITEMS[choice]
	if player.gear.has(item.id):
		remark = "You already have that."
	elif player.beads < item.price:
		remark = "You need %d more beads." % (item.price - player.beads)
		Sfx.play("fizzle")
	else:
		player.add_beads(-item.price)
		player.wear(item)
		remark = "Sold! It suits you."
		Sfx.play("heal")
	_refresh()


func _refresh() -> void:
	if not shopping:
		$Words.text = lines[line]
		$Help.text = "Space or X: next      Esc: leave"
		return
	var text := ""
	for i in Gear.ITEMS.size() + 1:
		text += ">  " if i == choice else "    "
		if i == Gear.ITEMS.size():
			text += "Leave"
		else:
			var item: Dictionary = Gear.ITEMS[i]
			text += "%s   (%s)\n" % [item.name, "yours" if player.gear.has(item.id) else "%d beads" % item.price]
	$Words.text = text
	var about: String = "" if choice >= Gear.ITEMS.size() else Gear.ITEMS[choice].about
	$Help.text = (remark if remark != "" else about) + "\nUp / Down: choose      Space or X: buy      Esc: leave"
