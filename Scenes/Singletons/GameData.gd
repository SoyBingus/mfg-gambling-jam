extends Node

# Player stats that is needed to be remembered
var requiredAmount: int = 0
var coinTotal: int = 0
var health: int = 5
var score: int = 0

var bonusMultiplier: int = 0
var bonusCoins: int = 0
var bonusTokens: int = 0

var shopTokens: int = 0
var ownedUpgrades: Array = []

var currentRound: int = 1

# Target coins for each round
const ROUND_GOALS: Dictionary = {
	1: 60,
	2: 90,
	3: 130,
	4: 180,
	5: 250,
	6: 330,
	7: 430,
	8: 550,
	9: 700,
	10: 900,
}
# Slightly inefficient dictionary
var slotCombo: Dictionary = {
	# Triples
	"111": 5,
	"222": 5,
	"333": 5,
	"444": 5,
	"555": 5,
	"666": 5,
	"777": 6,
	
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
	# Permanent
	"pacemaker": {
		"name": "Pacemaker",
		"cost": 20,
		"desc": "+1 health permanently"
	},
	"hip_replacement": {
		"name": "Hip Replacement",
		"cost": 30,
		"desc": "+2 to multiplier"
	},
	"machine_vulture": {
		"name": "Machine Vulture",
		"cost": 20,
		"desc": "+5 to coins"
	},
	"loose_change": {
		"name": "Loose Change",
		"cost": 10,
		"desc": "+2 to coins"
	},
	"tax_refund": {
		"name": "Tax Refund",
		"cost": 35,
		"desc": "+10 shop coins after every round won"
	},
	"double_down": {
		"name": "Double Down",
		"cost": 15,
		"desc": "+1 to multiplier"
	},
	"resucitation": {
		"name": "Resucitation",
		"cost": 45,
		"desc": "+2 health permanently"
	},
	# Trigger
	"high_roller": {
		"name": "High Roller",
		"cost": 60,
		"desc": "+3 to multiplier if Three of a Kind is rolled"
	},
	"low_ball": {
		"name": "Low Ball",
		"cost": 25,
		"desc": "+5 to chips if roll is less that 10"
	},
	"straight_shooter": {
		"name": "Straight Shooter",
		"cost": 40,
		"desc": "+3 to multiplier if a Straight is rolled"
	},
	"last_gasp": {
		"name": "Last Gasp",
		"cost": 50,
		"desc": "+5 to multiplier on your final spin"
	},
	"sundowning": {
		"name": "Sundowning",
		"cost": 40,
		"desc": "25% chance to add +2 to mult"
	},
	"odd_couple": {
		"name": "Odd Couple",
		"cost": 25,
		"desc": "+2 to multiplier if a Pair is rolled"
	},
	"heavy_hitter": {
		"name": "Heavy Hitter",
		"cost": 30,
		"desc": "+10 to chips if the roll is 16 or more"
	},
}

# After round 10, goal grows 25% every round
func getGoal() -> int:
	if ROUND_GOALS.has(currentRound):
		return ROUND_GOALS[currentRound]
	var goal = ROUND_GOALS[ROUND_GOALS.size()]
	for i in range(currentRound - ROUND_GOALS.size()):
		goal = int(goal * 1.25)
	return goal

func hasUpgrade(name):
	return ownedUpgrades.has(name)
