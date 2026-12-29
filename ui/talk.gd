extends ColorRect
## The box at the top of the screen for talking and shopping.

const Gear := preload("res://player/gear.gd")
const GearArt := preload("res://player/gear_art.gd")
## The pages of a shop, in order. A page only shows if the shop sells that kind.
const PAGES := ["main", "armor", "side", "accessory"]
const PAGE_NAMES := {"main": "Weapons", "armor": "Armor", "side": "Side weapons", "accessory": "Accessories"}

var mode := "talk"          # "talk" or "shop"
var lines: PackedStringArray = []
var line := 0
var shop_after := ""        # whose shop opens when the talking is done
var items: Array = []       # what the menu is showing
var choice := 0
var remark := ""
var pages: Array = []       # empty if this shop doesn't need pages
var page := 0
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
	elif mode != "talk" and pages.size() > 1 and event.is_action_pressed("move_left"):
		_turn_page(-1)
	elif mode != "talk" and pages.size() > 1 and event.is_action_pressed("move_right"):
		_turn_page(1)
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
	pages = PAGES.filter(func(kind: String) -> bool:
		return Gear.ITEMS.any(func(item: Dictionary) -> bool:
			return item.seller == shop_after and item.get("slot", "") == kind))
	page = 0
	items = _things_for_sale()
	choice = 0
	remark = ""


func _turn_page(step: int) -> void:
	page = posmod(page + step, pages.size())
	items = _things_for_sale()
	choice = 0
	remark = ""
	Sfx.play("talk")
	_refresh()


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
	elif item.has("made_of") and _pieces(item) < item.pieces:
		remark = "Bring me %d more pieces of %s. Look in %s." % [item.pieces - _pieces(item), item.made_of, item.found_in]
		Sfx.play("fizzle")
	elif player.beads < item.price:
		remark = "You need %d more beads." % (item.price - player.beads)
		Sfx.play("fizzle")
	else:
		player.add_beads(-item.price)
		if item.has("made_of"):
			player.pieces[item.made_of] -= item.pieces
		player.get_gear(item)
		remark = item.get("thanks", "Sold! Put it on at a lit lantern.")
		items = _things_for_sale()  # something hidden may show up now
		Sfx.play("heal")


## Leaves out anything that needs something Wick does not have yet.
func _things_for_sale() -> Array:
	return Gear.ITEMS.filter(func(item: Dictionary) -> bool:
		return item.seller == shop_after and (pages.is_empty() or item.get("slot", "") == pages[page]) \
				and (not item.has("needs") or player.gear.has(item.needs)))


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


## The page names along the top, and a picture of the thing being looked at.
func _draw() -> void:
	if mode != "shop":
		return
	var font := ThemeDB.fallback_font
	var x := size.x - 28.0
	for i in range(pages.size() - 1, -1, -1):
		var words: String = PAGE_NAMES[pages[i]]
		var wide := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 24.0
		x -= wide
		var here := i == page
		draw_rect(Rect2(x, 14, wide - 6.0, 32), Color(1.0, 0.72, 0.35, 0.95) if here else Color(1, 1, 1, 0.08))
		draw_string(font, Vector2(x + 9.0, 36), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.12, 0.07, 0.1) if here else Color(1, 0.93, 0.8, 0.75))
	if choice < items.size() and items[choice].has("slot"):
		var middle := Vector2(size.x - 105.0, 122.0)
		draw_circle(middle, 58.0, Color(0, 0, 0, 0.35))
		draw_arc(middle, 58.0, 0.0, TAU, 40, Color(1.0, 0.72, 0.35, 0.5), 2.0)
		draw_set_transform(middle, 0.0, Vector2(1.6, 1.6))
		GearArt.draw_icon(self, items[choice].id, Vector2.ZERO, Time.get_ticks_msec() / 1000.0)
		draw_set_transform(Vector2.ZERO)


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
	$Help.text = (remark if remark != "" else about) + "\n" + ("Left / Right: page      " if pages.size() > 1 else "") + "Up / Down: choose      E or Space: buy      Esc: leave"


## The box grows when there is a lot to choose from.
func _make_room(rows: int) -> void:
	var more := maxi(rows - 5, 0) * 29.0
	size.y = 260.0 + more
	$Edge.position.y = 256.0 + more
	$Words.size.y = 146.0 + more
	$Help.position.y = 198.0 + more


func _note(item: Dictionary) -> String:
	if player.gear.has(item.id):
		return "(yours)"
	if item.has("made_of"):
		return "(%d of %d %s)" % [mini(_pieces(item), item.pieces), item.pieces, item.made_of]
	return "(%d beads)" % item.price


## How many of the pieces for this Wick has.
func _pieces(item: Dictionary) -> int:
	return player.pieces.get(item.made_of, 0)
