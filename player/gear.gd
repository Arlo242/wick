extends RefCounted
## Everything the villagers sell. Change a price or add your own here.
## "adds" is a list of player numbers and how much each one goes up.
## Most gear has to be put on at a lit lantern. Anything "always_on" works by itself.

## How many pieces Wick can wear at once.
const SLOTS := 2

const ITEMS := [
	{
		"id": "blue_match", "seller": "smith", "name": "Blue-Hot Match", "price": 90,
		"about": "Every swing hurts twice as much. Always in use.",
		"always_on": true,
		"thanks": "Sold! It's in your hand already.",
		"adds": {"attack_damage": 1},
	},
	{
		"id": "thick_wax", "seller": "smith", "name": "Thick Wax Armor", "price": 70,
		"about": "Two more flames of health.",
		"adds": {"max_health": 2},
	},
	{
		"id": "ember_pouch", "seller": "smith", "name": "Ember Pouch", "price": 35,
		"about": "Carry three more embers.",
		"adds": {"max_embers": 3},
	},
	{
		"id": "quick_wick", "seller": "smith", "name": "Quick Wick", "price": 25,
		"about": "Heal almost twice as fast.",
		"adds": {"heal_seconds": -0.35},
	},
	{
		"id": "fox_fire", "seller": "fox", "name": "Fox Fire", "price": 80,
		"about": "Flare burns twice as strong, grows much bigger, and even hurts curled-up water bears.",
		"always_on": true,
		"thanks": "The fox breathes on your flame. Your Flare is Fox Fire now!",
		"adds": {"flare_damage": 3, "flare_size": 0.7},
	},
]
