extends RefCounted
## Everything the smith sells. Change a price or add your own here.
## "adds" is a list of player numbers and how much each one goes up.
## Most gear has to be put on at a lit lantern. A "weapon" is always in use.

## How many pieces Wick can wear at once.
const SLOTS := 2

const ITEMS := [
	{
		"id": "blue_match", "name": "Blue-Hot Match", "price": 90,
		"about": "Every swing hurts twice as much. Always in use.",
		"weapon": true,
		"adds": {"attack_damage": 1},
	},
	{
		"id": "thick_wax", "name": "Thick Wax Armor", "price": 70,
		"about": "Two more flames of health.",
		"adds": {"max_health": 2},
	},
	{
		"id": "ember_pouch", "name": "Ember Pouch", "price": 35,
		"about": "Carry three more embers.",
		"adds": {"max_embers": 3},
	},
	{
		"id": "quick_wick", "name": "Quick Wick", "price": 25,
		"about": "Heal almost twice as fast.",
		"adds": {"heal_seconds": -0.35},
	},
]
