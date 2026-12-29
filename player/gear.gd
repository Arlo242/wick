extends RefCounted
## Everything the villagers sell. Change a price or add your own here.
## "adds" is a list of player numbers and how much each one goes up.
## Something with "needs" stays hidden until Wick has the thing it names.
## Most gear has to be put on at a lit lantern. Anything "always_on" works by itself.

## How many pieces Wick can wear at once.
const SLOTS := 2

const ITEMS := [
	{
		"id": "blue_match", "seller": "smith", "name": "Blue-Hot Match", "price": 60,
		"about": "Every swing hurts twice as much. Always in use.",
		"always_on": true,
		"thanks": "Sold! It's in your hand already.",
		"adds": {"attack_damage": 1},
	},
	{
		"id": "thick_wax", "seller": "smith", "name": "Thick Wax Armor", "price": 50,
		"about": "Two more flames of health.",
		"adds": {"max_health": 2},
	},
	{
		"id": "ember_pouch", "seller": "smith", "name": "Ember Pouch", "price": 30,
		"about": "Carry three more embers.",
		"adds": {"max_embers": 3},
	},
	{
		"id": "quick_wick", "seller": "smith", "name": "Quick Wick", "price": 20,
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
	# Nobody sells these two. Wick gets them by beating candle keepers.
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
