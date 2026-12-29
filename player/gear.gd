extends RefCounted
## Everything Wick can own. Change a price or add your own here.
## "adds" is a list of player numbers and how much each one goes up.
## "slot" says where it goes: "main" (main weapon), "side" (side weapon),
## "armor" or "accessory". Slots can only be changed at a lit lantern.
## A weapon only counts while it is in Wick's hand.
## Anything "always_on" needs no slot and works by itself.
## A weapon that "throws" shoots something (player/thrown.gd).
## Something with "needs" stays hidden until Wick has the thing it names.

## How many of each kind Wick can carry at once.
## "side2" is a second place for a side weapon. It needs the Tool Belt.
const SLOTS := {"main": 1, "side": 1, "side2": 1, "armor": 1, "accessory": 2}
const SLOT_NAMES := {"main": "Main weapon", "side": "Side weapon", "side2": "Second side weapon", "armor": "Armor", "accessory": "Accessory"}

const ITEMS := [
	{
		"id": "match", "seller": "nobody", "name": "Matchstick", "price": 0, "slot": "main",
		"about": "Your trusty match. You have it from the start.",
		"at_start": true,
		"adds": {},
	},
	{
		"id": "blue_match", "seller": "smith", "name": "Blue-Hot Match", "price": 60, "slot": "main",
		"about": "Every swing hurts twice as much.",
		"adds": {"attack_damage": 1},
	},
	{
		"id": "hammer", "seller": "smith", "name": "Matchbox Hammer", "price": 55, "slot": "main",
		"about": "A bit slow, but it hits twice as hard and knocks enemies back.",
		"adds": {"attack_damage": 1, "attack_wait": 0.15, "blow_back": 0.7},
	},
	{
		"id": "storm_staff", "seller": "nobody", "name": "Storm Staff", "price": 0, "slot": "main",
		"about": "Long reach. Every third hit zaps enemies nearby.",
		"adds": {"attack_reach": 26.0, "attack_wait": 0.06, "zap_damage": 2},
	},
	{
		"id": "ice_staff", "seller": "nobody", "name": "Ice Staff", "price": 0, "slot": "main",
		"about": "Long reach. Every third hit freezes an enemy solid.",
		"adds": {"attack_reach": 26.0, "attack_wait": 0.06, "freeze_seconds": 2.5},
	},
	{
		"id": "wind_staff", "seller": "nobody", "name": "Wind Staff", "price": 0, "slot": "main",
		"about": "Blows enemies far back. Every third hit sends out a gust.",
		"adds": {"attack_reach": 26.0, "attack_wait": 0.02, "gust_damage": 1, "blow_back": 1.3},
	},
	{
		"id": "fire_staff", "seller": "nobody", "name": "Fire Staff", "price": 0, "slot": "main",
		"about": "Long reach. Enemies you hit keep burning for a while.",
		"adds": {"attack_reach": 26.0, "attack_wait": 0.06, "burns": 3},
	},
	{
		"id": "trident", "seller": "nobody", "name": "Coral Trident", "price": 0, "slot": "main",
		"about": "The longest reach of all, and it hits twice as hard as a match.",
		"adds": {"attack_reach": 44.0, "attack_damage": 1, "attack_wait": 0.1},
	},
	{
		"id": "spear", "seller": "smith", "name": "Toothpick Spear", "price": 25, "slot": "side",
		"about": "Reaches much farther, but swings slower.",
		"adds": {"attack_reach": 36.0, "attack_wait": 0.16},
	},
	{
		"id": "needle", "seller": "smith", "name": "Sewing Needle", "price": 20, "slot": "side",
		"about": "Very quick swings, but you have to get close.",
		"adds": {"attack_reach": -16.0, "attack_wait": -0.14},
	},
	{
		"id": "hairpin", "seller": "smith", "name": "Hairpin Boomerang", "price": 30, "slot": "side",
		"about": "Flies out and comes back, and can hit both ways.",
		"throws": true,
		"adds": {"attack_wait": 0.13},
	},
	{
		"id": "bow", "seller": "smith", "name": "Thread Bow", "price": 40, "slot": "side",
		"about": "Shoots arrows a long way. Up and down work too.",
		"throws": true,
		"adds": {"attack_wait": 0.23},
	},
	{
		"id": "quill", "seller": "nobody", "name": "Quill Fan", "price": 0, "slot": "side",
		"about": "Throws three sharp quills. Best from close by.",
		"throws": true,
		"adds": {"attack_wait": 0.2},
	},
	{
		"id": "book_armor", "seller": "nobody", "name": "Book Cover", "price": 0, "slot": "armor",
		"about": "One more flame, and you stay safe much longer after a hit.",
		"adds": {"max_health": 1, "safe_seconds_after_hurt": 0.9},
	},
	{
		"id": "thick_wax", "seller": "smith", "name": "Thick Wax Armor", "price": 50, "slot": "armor",
		"about": "Two more flames of health.",
		"adds": {"max_health": 2},
	},
	{
		"id": "ember_pouch", "seller": "smith", "name": "Ember Pouch", "price": 30, "slot": "accessory",
		"about": "Carry three more embers.",
		"adds": {"max_embers": 3},
	},
	{
		"id": "quick_wick", "seller": "smith", "name": "Quick Wick", "price": 20, "slot": "accessory",
		"about": "Heal almost twice as fast.",
		"adds": {"heal_seconds": -0.35},
	},
	{
		"id": "blue_fire", "seller": "fox", "name": "Blue Fire", "price": 40,
		"about": "Flare burns hotter and grows bigger.",
		"always_on": true,
		"thanks": "Your Flare burns blue now! And Rowan has something new to teach you...",
		"adds": {"flare_damage": 1, "flare_size": 0.3},
	},
	{
		"id": "fox_fire", "seller": "fox", "name": "Fox Fire", "price": 80, "needs": "blue_fire",
		"about": "Twice as strong as a plain Flare, much bigger, and it even hurts curled-up water bears.",
		"always_on": true,
		"thanks": "The fox breathes on your flame. Your Flare is Fox Fire now!",
		"adds": {"flare_damage": 2, "flare_size": 0.4},
	},
	# The shaman on the mountain teaches this one.
	{
		"id": "fire_breath", "seller": "nobody", "name": "Fire Breath", "price": 0,
		"about": "Hold G to breathe fire.",
		"always_on": true,
		"adds": {"can_breathe": 1},
	},
	# The library keeps this one.
	{
		"id": "wick_rope", "seller": "nobody", "name": "Wick Rope", "price": 0,
		"about": "Hold R near a brass hook to swing. Let go to fly!",
		"always_on": true,
		"adds": {"can_rope": 1},
	},
	{
		"id": "bookmark", "seller": "nobody", "name": "Bookmark", "price": 0, "slot": "accessory",
		"about": "Your rope reaches farther, and swings faster.",
		"adds": {"rope_reach": 90.0, "swing_push": 350.0, "swing_top_speed": 110.0},
	},
	{
		"id": "paper_wings", "seller": "nobody", "name": "Paper Wings", "price": 0, "slot": "accessory",
		"about": "Hold jump while you fall to glide.",
		"adds": {"glides": 1},
	},
	# From the drowned city.
	{
		"id": "air_bubble", "seller": "nobody", "name": "Air Bubble", "price": 0,
		"about": "Now you can swim in water! Up, down, and jump to leap out.",
		"always_on": true,
		"adds": {"can_swim": 1},
	},
	{
		"id": "fish_fin", "seller": "nobody", "name": "Fish Fin", "price": 0, "slot": "accessory",
		"about": "Swim much faster.",
		"adds": {"swim_speed": 110.0},
	},
	{
		"id": "pearl", "seller": "nobody", "name": "Glowing Pearl", "price": 0, "slot": "accessory",
		"about": "Every enemy you beat drops two more beads.",
		"adds": {"extra_beads": 2},
	},
	{
		"id": "shell_armor", "seller": "nobody", "name": "Shell Armor", "price": 0, "slot": "armor",
		"about": "Three more flames, but it is heavy, so you run slower.",
		"adds": {"max_health": 3, "run_speed": -45.0},
	},
	# The smith makes this one out of pieces of coral (world/piece.gd).
	{
		"id": "coral_armor", "seller": "smith", "name": "Coral Armor", "price": 0, "slot": "armor",
		"about": "Two more flames, and its spikes hurt anything that bumps into you.",
		"made_of": "coral", "pieces": 5, "found_in": "the drowned city",
		"thanks": "Five pieces, all done! Put it on at a lit lantern.",
		"adds": {"max_health": 2, "spikes": 2},
	},
	{
		"id": "obsidian_armor", "seller": "forge", "name": "Obsidian Armor", "price": 0, "slot": "armor",
		"about": "Two more flames, and you can swim in lava! Watch the wax bar: when it is empty, you start to burn.",
		"made_of": "obsidian", "pieces": 5, "found_in": "the volcano",
		"thanks": "Still warm! Put it on at a lit lantern.",
		"adds": {"max_health": 2, "lava_proof": 1},
	},
	# Slag in Emberhold makes this one out of magma chunks.
	{
		"id": "magma_scythe", "seller": "forge", "name": "Magma Scythe", "price": 0, "slot": "main",
		"about": "A big sweep that does 2 damage and sets enemies on fire.",
		"made_of": "magma", "pieces": 5, "found_in": "the lava pools of the volcano",
		"thanks": "Hold it by the cool end! Put it on at a lit lantern.",
		"adds": {"attack_damage": 1, "attack_wait": 0.1, "attack_reach": 24.0, "burns": 1},
	},
	# From the shops in Emberhold, the village in the volcano.
	{
		"id": "obsidian_dagger", "seller": "forge", "name": "Obsidian Dagger", "price": 50, "slot": "main",
		"about": "Short, but so fast that it hits twice in the time of one swing.",
		"adds": {"attack_wait": -0.14, "attack_reach": -10.0},
	},
	{
		"id": "bomb", "seller": "forge", "name": "Ember Bombs", "price": 45, "slot": "side",
		"about": "Throw one in an arc. It hurts everything near where it lands.",
		"throws": true,
		"adds": {"attack_damage": 1, "attack_wait": 0.5},
	},
	{
		"id": "ash_cloak", "seller": "forge", "name": "Ash Cloak", "price": 45, "slot": "armor",
		"about": "One more flame, and you can dash again much sooner.",
		"adds": {"max_health": 1, "dash_wait": -0.25},
	},
	{
		"id": "bellows", "seller": "charms", "name": "Tiny Bellows", "price": 40, "slot": "accessory",
		"about": "Your Flare costs one ember less.",
		"adds": {"flare_cost": -1},
	},
	{
		"id": "soot_socks", "seller": "charms", "name": "Soot Socks", "price": 30, "slot": "accessory",
		"about": "You run a bit faster.",
		"adds": {"run_speed": 40.0},
	},
	{
		"id": "magma_heart", "seller": "nobody", "name": "Magma Heart", "price": 0, "slot": "accessory",
		"about": "Whatever weapon you use, your hits burn a little longer.",
		"adds": {"burns": 1},
	},
	# Nobody sells these. They are hidden around the cave (world/treasure.tscn).
	{
		"id": "magma_slam", "seller": "nobody", "name": "Magma Slam", "price": 0,
		"about": "In the air, hold down and press dash to crash to the ground!\nIt can break cracked floors.",
		"always_on": true,
		"adds": {"can_slam": 1},
	},
	{
		"id": "firegate", "seller": "nobody", "name": "Firegate", "price": 0,
		"about": "Press T at a lit lantern to open a gate of fire.\nYou can travel to any other lantern with a gate.",
		"always_on": true,
		"adds": {"can_gate": 1},
	},
	# Hidden under cracked floors.
	{
		"id": "heavy_boots", "seller": "nobody", "name": "Heavy Boots", "price": 0, "slot": "accessory",
		"about": "Your Magma Slam hits harder and reaches further.",
		"adds": {"slam_damage": 2, "slam_reach": 50.0},
	},
	{
		"id": "moss_cloak", "seller": "nobody", "name": "Moss Cloak", "price": 0, "slot": "armor",
		"about": "One more flame, and healing costs one ember less.",
		"adds": {"max_health": 1, "embers_to_heal": -1},
	},
	{
		"id": "echo_crystal", "seller": "nobody", "name": "Echo Crystal", "price": 0, "slot": "accessory",
		"about": "Your Flare hits harder.",
		"adds": {"flare_damage": 2},
	},
	{
		"id": "lucky_button", "seller": "nobody", "name": "Lucky Button", "price": 0, "slot": "accessory",
		"about": "Every enemy you beat drops one more bead.",
		"adds": {"extra_beads": 1},
	},
	{
		"id": "thimble", "seller": "nobody", "name": "Thimble Helmet", "price": 0, "slot": "accessory",
		"about": "After a hit, you stay safe for longer.",
		"adds": {"safe_seconds_after_hurt": 0.6},
	},
	{
		"id": "moth_ribbon", "seller": "nobody", "name": "Moth Ribbon", "price": 0, "slot": "accessory",
		"about": "You can dash again much sooner.",
		"adds": {"dash_wait": -0.2},
	},
	{
		"id": "jelly_bell", "seller": "nobody", "name": "Jelly Bell", "price": 0, "slot": "accessory",
		"about": "Bounce higher when you swing down on something.",
		"adds": {"bounce_speed": 110.0},
	},
	{
		"id": "petal_shoes", "seller": "nobody", "name": "Petal Shoes", "price": 0, "slot": "accessory",
		"about": "Run faster.",
		"adds": {"run_speed": 45.0},
	},
	{
		"id": "gear_claws", "seller": "nobody", "name": "Clockwork Claws", "price": 0, "slot": "accessory",
		"about": "Hold on to walls, and jump off them.",
		"adds": {"wall_jumps": 1},
	},
	{
		"id": "tool_belt", "seller": "nobody", "name": "Tool Belt", "price": 0, "slot": "accessory",
		"about": "Opens a slot for a second side weapon.",
		"adds": {},
	},
	{
		"id": "warm_coal", "seller": "nobody", "name": "Warm Coal", "price": 0, "slot": "accessory",
		"about": "Your Flare does one more damage.",
		"adds": {"flare_damage": 1},
	},
	{
		"id": "ember_ring", "seller": "nobody", "name": "Ember Ring", "price": 0, "slot": "accessory",
		"about": "Healing uses one ember less.",
		"adds": {"embers_to_heal": -1},
	},
	# Nobody sells these two either. Wick gets them by beating candle keepers.
	{
		"id": "keeper_flame_1", "seller": "nobody", "name": "Keeper's Flame", "price": 0,
		"about": "One more flame.",
		"always_on": true,
		"adds": {"max_health": 1},
	},
	{
		"id": "keeper_flame_2", "seller": "nobody", "name": "Keeper's Flame", "price": 0,
		"about": "One more flame.",
		"always_on": true,
		"adds": {"max_health": 1},
	},
]


static func find(id: String) -> Dictionary:
	for item in ITEMS:
		if item.id == id:
			return item
	return {}


## What Wick carries in a new game.
static func slots_at_start() -> Dictionary:
	return {"main": ["match"], "side": [""], "side2": [""], "armor": [""], "accessory": ["", ""]}
