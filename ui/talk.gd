extends ColorRect
## The box at the top of the screen for talking and shopping.

const Gear := preload("res://player/gear.gd")

var mode := "talk"          # "talk" or "shop"
var lines: PackedStringArray = []
var line := 0
var shop_after := ""        # whose shop opens when the talking is done
var items: Array = []       # what the menu is showing
var choice := 0
var remark := ""
var player: Node2D


func start(who: String, words: PackedStringArray, shop: String) -> void:
	_open(who)
	mode = "talk"
	lines = words
	line = 0
	shop_after = shop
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
	elif mode != "talk" and event.is_action_pressed("aim_up"):
		_move(-1)
	elif mode != "talk" and event.is_action_pressed("aim_down"):
		_move(1)
	elif event.is_action_pressed("jump") or event.is_action_pressed("attack") or event.is_action_pressed("ui_accept") \
			or event.is_action_pressed("talk"):
		_choose()
	return true


func _open(who: String) -> void:
	player = get_tree().get_first_node_in_group("player")
	player.frozen = true
	$Name.text = who
	show()


func _open_shop() -> void:
	mode = "shop"
	items = _things_for_sale()
	choice = 0
	remark = ""


func _move(step: int) -> void:
	choice = posmod(choice + step, items.size() + 1)
	remark = ""
	Sfx.play("talk")
	_refresh()


func _choose() -> void:
	if mode == "talk":
		line += 1
		if line < lines.size():
			Sfx.play("talk")
		elif shop_after != "":
			_open_shop()
		else:
			close()
			return
	elif choice >= items.size():
		close()
		return
	else:
		_buy(items[choice])
	_refresh()


func _buy(item: Dictionary) -> void:
	if player.gear.has(item.id):
		remark = "You already have that."
	elif player.beads < item.price:
		remark = "You need %d more beads." % (item.price - player.beads)
		Sfx.play("fizzle")
	else:
		player.add_beads(-item.price)
		player.get_gear(item)
		remark = item.get("thanks", "Sold! Put it on at a lit lantern.")
		items = _things_for_sale()  # something hidden may show up now
		Sfx.play("heal")


## Leaves out anything that needs something Wick does not have yet.
func _things_for_sale() -> Array:
	return Gear.ITEMS.filter(func(item: Dictionary) -> bool:
		return item.seller == shop_after and (not item.has("needs") or player.gear.has(item.needs)))


func _refresh() -> void:
	_make_room(items.size() + 1 if mode == "shop" else 1)
	if mode == "talk":
		$Words.text = lines[line]
		$Help.text = "E or Space: next      Esc: leave"
		return
	var text := ""
	for i in items.size():
		text += (">  " if i == choice else "    ") + items[i].name + "   " + _note(items[i]) + "\n"
	text += (">  " if choice == items.size() else "    ") + "Leave"
	$Words.text = text
	var about: String = "" if choice >= items.size() else items[choice].about
	$Help.text = (remark if remark != "" else about) + "\nUp / Down: choose      E or Space: buy      Esc: leave"


## The box grows when there is a lot to choose from.
func _make_room(rows: int) -> void:
	var more := maxi(rows - 5, 0) * 29.0
	size.y = 260.0 + more
	$Edge.position.y = 256.0 + more
	$Words.size.y = 146.0 + more
	$Help.position.y = 198.0 + more


func _note(item: Dictionary) -> String:
	var kind: String = Gear.SLOT_NAMES[item.slot].to_lower() + ", " if item.has("slot") else ""
	return "(%s%s)" % [kind, "yours" if player.gear.has(item.id) else "%d beads" % item.price]
