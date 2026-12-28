extends ColorRect
## The box at the top of the screen for talking, shopping and changing gear.

const Gear := preload("res://player/gear.gd")

var mode := "talk"          # "talk", "shop" or "equip"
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


## The menu for putting gear on and taking it off.
func start_equip(saved: bool) -> void:
	var news := "Game saved. " if saved else "The game could not be saved. "
	_open("Resting")
	var owned := Gear.ITEMS.filter(func(item: Dictionary) -> bool:
		return player.gear.has(item.id) and not item.has("always_on"))
	if owned.is_empty():
		mode = "talk"
		lines = [news + "Your flames are full again."]
		line = 0
		shop_after = ""
	else:
		_open_menu("equip", owned)
		remark = news + "You can change your gear here."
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


func _open_menu(new_mode: String, new_items: Array) -> void:
	mode = new_mode
	items = new_items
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
			_open_menu("shop", Gear.ITEMS.filter(func(item: Dictionary) -> bool: return item.seller == shop_after))
		else:
			close()
			return
	elif choice >= items.size():
		close()
		return
	elif mode == "shop":
		_buy(items[choice])
	else:
		_swap(items[choice])
	_refresh()


func _buy(item: Dictionary) -> void:
	if player.gear.has(item.id):
		remark = "You already have that."
	elif _is_locked(item):
		remark = "You need %s first." % _name_of(item.needs)
		Sfx.play("fizzle")
	elif player.beads < item.price:
		remark = "You need %d more beads." % (item.price - player.beads)
		Sfx.play("fizzle")
	else:
		player.add_beads(-item.price)
		player.get_gear(item)
		remark = item.get("thanks", "Sold! Put it on at a lit lantern.")
		Sfx.play("heal")


func _is_locked(item: Dictionary) -> bool:
	return item.has("needs") and not player.gear.has(item.needs)


func _name_of(id: String) -> String:
	for item in Gear.ITEMS:
		if item.id == id:
			return item.name
	return id


func _swap(item: Dictionary) -> void:
	if player.swap_gear(item):
		get_tree().get_first_node_in_group("main").save_at_lantern()
		remark = "You put it on." if player.worn.has(item.id) else "You took it off."
		Sfx.play("heal")
	else:
		remark = "You can only wear %d at once. Take something off first." % Gear.SLOTS
		Sfx.play("fizzle")


func _refresh() -> void:
	if mode == "talk":
		$Words.text = lines[line]
		$Help.text = "E or Space: next      Esc: leave"
		return
	var text := ""
	for i in items.size():
		text += (">  " if i == choice else "    ") + items[i].name + "   " + _note(items[i]) + "\n"
	text += (">  " if choice == items.size() else "    ") + "Leave"
	$Words.text = text
	if mode == "equip":
		$Name.text = "Your gear   (wearing %d of %d)" % [player.slots_used(), Gear.SLOTS]
	var about: String = "" if choice >= items.size() else items[choice].about
	var verb := "buy" if mode == "shop" else "put on or take off"
	$Help.text = (remark if remark != "" else about) + "\nUp / Down: choose      E or Space: %s      Esc: leave" % verb


func _note(item: Dictionary) -> String:
	if mode == "equip":
		return "(wearing)" if player.worn.has(item.id) else ""
	if _is_locked(item):
		return "(needs %s)" % _name_of(item.needs)
	return "(yours)" if player.gear.has(item.id) else "(%d beads)" % item.price
