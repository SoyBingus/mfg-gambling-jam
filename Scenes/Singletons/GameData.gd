extends Node

# Player stats that is needed to be remembered
var requiredAmount: int = 0
var coinTotal: int = 0
var health: int = 5

var bonusMultiplier: int = 0
var bonusCoins: int = 0

var shopTokens: int = 0
var ownedUpgrades: Array = []

# Slightly inefficient dictionary
var slotCombo: Dictionary = {
	# Triples
	"111": 3,
	"222": 3,
	"333": 3,
	"444": 3,
	"555": 3,
	"666": 3,
	"777": 5,
	
	# Straights
	"123": 4,
	"234": 4,
	"345": 4,
	"456": 4,
	"567": 4,
	
	# Pairs
	"112": 2, "113": 2, "114": 2, "115": 2, "116": 2, "117": 2,
	"122": 2, "223": 2, "224": 2, "225": 2, "226": 2, "227": 2,
	"133": 2, "233": 2, "334": 2, "335": 2, "336": 2, "337": 2,
	"144": 2, "244": 2, "344": 2, "445": 2, "446": 2, "447": 2,
	"155": 2, "255": 2, "355": 2, "455": 2, "556": 2, "557": 2,
	"166": 2, "266": 2, "366": 2, "466": 2, "566": 2, "667": 2,
	"177": 2, "277": 2, "377": 2, "477": 2, "577": 2, "677": 2,
}

const UPGRADES: Dictionary = {
	"Pacemaker": {
		"name": "Pacemaker",
		"cost": 20,
		"desc": "+1 health permanently"
	},
	"Hip Replacement": {
		"name": "Hip Replacement",
		"cost": 30,
		"desc": "+2 to multiplier"
	},
	"Machine Vulture": {
		"name": "Machine Vulture",
		"cost": 30,
		"desc": "+5 to coins"
	},
	"Loose Change": {
		"name": "Loose Change",
		"cost": 10,
		"desc": "+2 to coins"
	},
	"High Roller": {
		"name": "High Roller",
		"cost": 60,
		"desc": "+3 to multiplier if Three of a Kind is rolled"
	},
	"Low Ball": {
		"name": "Low Ball",
		"cost": 25,
		"desc": "+5 to chips if roll is less than 10"
	},
}
