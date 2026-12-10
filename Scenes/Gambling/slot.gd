extends Node2D

#### Signals ####
signal died
signal won

#### Variables ####
var roundHealth: int = 0
var dead: bool = false
var canReroll = true

@onready var handle = $SlotContainer/Handle

var slotData: Dictionary = {
		"One": preload("res://Scenes/SlotNumbers/one.tscn"),
		"Two": preload("res://Scenes/SlotNumbers/two.tscn"),
		"Three": preload("res://Scenes/SlotNumbers/three.tscn"),
		"Four": preload("res://Scenes/SlotNumbers/four.tscn"),
		"Five": preload("res://Scenes/SlotNumbers/five.tscn"),
		"Six": preload("res://Scenes/SlotNumbers/six.tscn"),
		"Seven": preload("res://Scenes/SlotNumbers/seven.tscn")
	}
	
func _ready() -> void:
	roundHealth = GameData.health
	print("Goal coins is: ", GameData.requiredAmount + 50)
	
func _input(_event: InputEvent) -> void:
	# Have to wait for timer to expire before you can reroll again
	if _event.is_action_pressed("Space") and canReroll:
		canReroll = false
		handle.flip_v = 1
		handle.position = Vector2(-280.0, 240)
		handle.get_node("Timer").wait_time = 0.5
		handle.get_node("Timer").start()
		
		roundHealth -= 1
		print("Health remaining is: ", roundHealth)
		
		# arrayValue is the result of the slot roll now an Array
		var arrayValue = displayRoll()
		finalOutput(arrayValue)

func _process(_delta: float) -> void:
	# Signal emitted on player health reaching 0
	if roundHealth <= 0:
		died.emit()
		
# Ugly function that instantiates the randRoll to their designated segments
func displayRoll() -> Array:
	var resultArray: Array = []
	var _result = 0
	var posChange = 0
	for i in range(3):
		var slot = randRoll()
		resultArray.append(slot)
		# Result of all slots
		_result += slot
		# Finds the random item in Dictionary, then instantiates it
		# add the -1 to slot so the slot on screen and the value returned is the same
		var randomSlot = slotData.keys()[slot - 1]
		var output = slotData[randomSlot]
		var scene = output.instantiate()
		$SlotContainer.add_child(scene)
		# Puts the slot icon in its necessary position
		scene.position = Vector2(-80 + posChange, -60)
		posChange += 80

	return resultArray

# Randomly picks an integer index value based on the size of the dictionary
func randRoll():
	var size = slotData.size()
	# +1 to dictionary size makes it so 7 doesnt loop back to 0
	var index = randi() % size + 1
	return index
	
# Semi temporary function that will do the math for the final score outcome per turn
func finalOutput(arrayValue: Array):
	var intValue = arrayToInt(arrayValue)
	# Adds in bonusCoins from upgrades
	intValue += GameData.bonusCoins
	var finalValue: int = 0
	# finalValue multiplier is calculated from the value of the dictionary
	if GameData.slotCombo.has(arrayToString(arrayValue)):
		# Final value is coincount * applicable number combinations + bonusMultiplier
		finalValue = intValue * GameData.slotCombo[arrayToString(arrayValue)] + GameData.bonusMultiplier
	else:
		finalValue = intValue + GameData.bonusMultiplier
	print("The final role value is: ", finalValue)
	GameData.coinTotal += finalValue
	print("Your coins is currently: ", GameData.coinTotal)
	if GameData.coinTotal >= GameData.requiredAmount + 50:
		won.emit()
		
# Converts the slot array to integer
func arrayToInt(tempValue: Array):
	var intValue = 0
	# Gets each value in the array and adds it to sum total
	for value in tempValue:
		intValue += value
	return intValue

# Converts the slot array to string
func arrayToString(arrayValue: Array):
	var strValue: String = "" 
	# Sorts in ascending order
	arrayValue.sort()
	# Gets each value in the array and adds it to a string
	for value in arrayValue:
		strValue += str(value)
	print("The combination is: ", strValue)
	return strValue
	
# Loads the game over screen when signal detected
func _on_died() -> void:
	# Resets stats
	GameData.requiredAmount = 0
	GameData.coinTotal = 0
	get_tree().change_scene_to_file("res://Scenes/GameScenes/gameover.tscn")

# Win condition per round, needs to be changed
func _on_won() -> void:
	# Stat updates for next round
	roundHealth = GameData.health
	GameData.shopTokens += 20
	GameData.requiredAmount += 25
	GameData.coinTotal = 0
	get_tree().change_scene_to_file("res://Scenes/GameScenes/shop.tscn")


func _on_handle_timer_timeout() -> void:
	canReroll = true
	handle.flip_v = 0
	handle.position = Vector2(-280.0, -43)
