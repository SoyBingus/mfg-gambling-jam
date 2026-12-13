extends Node2D

#### Signals ####
signal died
signal won

#### Variables ####
var roundHealth: int = 0
var dead: bool = false
var canReroll = true
var roundOver = false

@onready var handleSound = $AudioContainer/HandlePull
@onready var slotBeep = $AudioContainer/SlotBeep
@onready var slotFinish = $AudioContainer/SlotFinish

@onready var winScreen = $WinScreen
@onready var goalLabel = $CanvasLayer/Control/GoalLabel

@onready var slotAnim = $SlotAnimation

@onready var handle = $SlotContainer/Handle

@onready var calcTick = $AudioContainer/CalcTick  
@onready var winSound = $AudioContainer/WinSound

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
	winScreen.visible = false
	roundHealth = GameData.health
	print("Goal coins is: ", GameData.getGoal())
	updateGoalLabel()
	
func _input(_event: InputEvent) -> void:
	# Have to wait for timer to expire before you can reroll again
	if _event.is_action_pressed("Space") and canReroll and not roundOver:
		canReroll = false
		slotAnim.play("slot_roll") #Plays roll animation
		handle.flip_v = 1
		handle.position = Vector2(-280.0, 240)
		handle.get_node("Timer").wait_time = 1.5 # How long the handle is down for
		handle.get_node("Timer").start()
		handleSound.pitch_scale = randf_range(0.95, 1.05) 
		handleSound.play()
		slotBeep.play()
		
		roundHealth -= 1
		print("Health remaining is: ", roundHealth)
		
		# Reset gran png
		$Control/GranBox/Gran.texture = load("res://Assets/Gran/GranNormal.png")
		
		var arrayValue = await displayRoll()
		await finalOutput(arrayValue)
		if roundOver:
			return
		if roundHealth <= 0:
			died.emit()
			return
		canReroll = true
		
		# Signal emitted on player health reaching 0
		if roundHealth <= 0:
			died.emit()
		

func _process(_delta: float) -> void:
	pass
		
# Ugly function that instantiates the randRoll to their designated segments
func displayRoll() -> Array:
	var resultArray: Array = []
	var _result = 0
	var posChange = 0
	for i in range(3):
		await get_tree().create_timer(0.5).timeout
		slotFinish.pitch_scale = randf_range(0.95, 1.05)
		slotFinish.play()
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
		var targetScale = scene.scale                  
		scene.scale = Vector2.ZERO
		var popTween = create_tween()
		popTween.tween_property(scene, "scale", targetScale, 0.25) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		posChange += 80

	return resultArray

# Randomly picks an integer index value based on the size of the dictionary
func randRoll():
	var size = slotData.size()
	# +1 to dictionary size makes it so 7 doesnt loop back to 0
	var index = randi() % size + 1
	return index
	
# Do the math for the final score outcome per turn
func finalOutput(arrayValue: Array):
	var intValue: int = arrayToInt(arrayValue)
	# Mult from upgrades that dont always apply
	var tempMult = 0
	
	var steps: Array = []
	steps.append("Roll: %d" % intValue)
	
	# Applies lowball if its in ownedUpgrades
	if GameData.hasUpgrade("low_ball") and intValue < 10:
		intValue += 5
		steps.append("Low Ball: +5")
	
	# Heavy Hitter checks the raw roll so other bonuses can't push it over
	if GameData.hasUpgrade("heavy_hitter") and arrayToInt(arrayValue) >= 16:
		intValue += 10
		steps.append("Heavy Hitter: +10")
		
	# Adds in bonusCoins from upgrades
	intValue += GameData.bonusCoins
	if GameData.bonusCoins > 0:
		steps.append("Bonus coins: +%d" % GameData.bonusCoins)
	
	var finalValue: int = 0
	var comboMult = 1                     # Default value for no combo
	var combo = arrayToString(arrayValue) # Sorts the array
	
	# multiplier triggers
	var comboLabel = comboName(arrayValue)
	if GameData.hasUpgrade("high_roller") and comboLabel == "Three of a Kind":
		tempMult += 3
		steps.append("High Roller: +3 mult")
	if GameData.hasUpgrade("straight_shooter") and comboLabel == "Straight":
		tempMult += 3
		steps.append("Straight Shooter: +3 mult")
	if GameData.hasUpgrade("odd_couple") and comboLabel == "Pair":
		tempMult += 2
		steps.append("Odd Couple: +2 mult")
	if GameData.hasUpgrade("last_gasp") and roundHealth <= 0:
		tempMult += 5
		steps.append("Last Gasp: +5 mult")
	if GameData.hasUpgrade("sundowning") and randf() < 0.25:
		tempMult += 2
		steps.append("Sundowning: +2 mult")
	
	# finalValue multiplier is calculated from the value of the dictionary
	if GameData.slotCombo.has(arrayToString(arrayValue)):
		comboMult = GameData.slotCombo[arrayToString(arrayValue)]
		steps.append("%s x%d" % [comboName(arrayValue), comboMult]) 
		# Final value is coincount * applicable number combinations + bonusMultiplier
		finalValue = intValue * (GameData.slotCombo[arrayToString(arrayValue)] + GameData.bonusMultiplier + tempMult)
		# Update Gran image
		granRoll(GameData.slotCombo[arrayToString(arrayValue)])
		comboFlash()               
		screenShake(comboMult * 2)
	else:
		steps.append("No combo x1")         
		finalValue = intValue * (1 + GameData.bonusMultiplier + tempMult)
	
	if GameData.bonusMultiplier > 0:           
		steps.append("Upgrades: +%d mult" % GameData.bonusMultiplier)
	
	var totalMult = comboMult + GameData.bonusMultiplier + tempMult  
	steps.append("%d x %d" % [intValue, totalMult])                  
	steps.append("Total: %d" % finalValue)                        
	
	print("The final roll value is: ", finalValue)
	GameData.coinTotal += finalValue
	print("Your coins is currently: ", GameData.coinTotal)
	
	# Update score
	GameData.score = finalValue * randi() % 4 # returns number between 0 to 4
	
	await playSteps(steps)
	updateGoalLabel()
	
	# Win condition
	if GameData.coinTotal >= GameData.getGoal():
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
	
# Changes Grans face depending on value in dictionary NEED TO CHANGE LAST TWO
func granRoll(rollValue):
	if rollValue == 2:
		$Control/GranBox/Gran.texture = load("res://Assets/Gran/GranHappy.png")
	elif rollValue == 3:
		$Control/GranBox/Gran.texture = load("res://Assets/Gran/GranEcstatic.png")
	elif rollValue == 4:
		$Control/GranBox/Gran.texture = load("res://Assets/Gran/GranCrazy.png")
	elif rollValue >= 5:
		$Control/GranBox/Gran.texture = load("res://Assets/Gran/GranTongue.png")
	else:
		pass
	
func animPlay():
	slotAnim.play("slot_roll")
	slotAnim.get_node("Timer").wait_time = 2.0
	slotAnim.get_node("Timer").start()
		
func playSteps(steps: Array) -> void:
	# Clear the previous roll's lines first
	for child in $CanvasLayer/Control/CalcBox.get_children():
		child.queue_free()

	for i in range(steps.size()):             
		var text = steps[i]                       
		var label = Label.new()
		label.text = text
		label.modulate.a = 0.0
		
		# NEW: gold, bigger Total line
		if text.begins_with("Total"):
			label.add_theme_color_override("font_color", Color.GOLD)
			label.add_theme_font_size_override("font_size", 32)
		elif "mult" in text:
			label.add_theme_color_override("font_color", Color.YELLOW)
		elif "+" in text:
			label.add_theme_color_override("font_color", Color.LIGHT_GREEN)
		
		$CanvasLayer/Control/CalcBox.add_child(label)

		# Each tick is a little higher than the last
		calcTick.pitch_scale = 1.0 + i * 0.08
		calcTick.play()

		var tween = create_tween()
		tween.tween_property(label, "modulate:a", 1.0, 0.2)
		await get_tree().create_timer(0.4).timeout
		
# For the display at the bottom right
func comboName(arr: Array) -> String:
	if arr[0] == arr[2]:
		return "Three of a Kind"
	if arr[0] == arr[1] or arr[1] == arr[2]:
		return "Pair"
	if arr[1] == arr[0] + 1 and arr[2] == arr[1] + 1:
		return "Straight"
	return ""
	
# Goal label displays coins required
func updateGoalLabel() -> void:
	goalLabel.text = "Round %d\nCoins: %d / %d\nSpins left: %d" % [
		GameData.currentRound, GameData.coinTotal, GameData.getGoal(), roundHealth]
	if GameData.coinTotal >= GameData.getGoal():
		goalLabel.add_theme_color_override("font_color", Color.LIGHT_GREEN)
	elif roundHealth <= 1:
		goalLabel.add_theme_color_override("font_color", Color.TOMATO)
	else:
		goalLabel.add_theme_color_override("font_color", Color.WHITE)
		
# Flashes the slot window yellow, fading back to normal
func comboFlash() -> void:
	$SlotContainer.modulate = Color(1.6, 1.5, 0.6)
	var tween = create_tween()
	tween.tween_property($SlotContainer, "modulate", Color.WHITE, 0.4)

# Quick random jitter, then back to where it started
func screenShake(strength: float) -> void:
	var origin = position
	var tween = create_tween()
	for i in range(6):
		tween.tween_property(self, "position", origin + Vector2(randf_range(-strength, strength), randf_range(-strength, strength)), 0.03)
	tween.tween_property(self, "position", origin, 0.03)
	
# Loads the game over screen when signal detected
func _on_died() -> void:
	# Resets stats
	GameData.requiredAmount = 0
	GameData.coinTotal = 0
	SceneFader.changeScene("res://Scenes/GameScenes/gameover.tscn")

# Win condition per round, needs to be changed
func _on_won() -> void:
	roundOver = true
	await get_tree().create_timer(1.0).timeout
	winSound.play()  
	winScreen.visible = true


func _on_handle_timer_timeout() -> void:
	handle.flip_v = 0
	handle.position = Vector2(-280.0, -43)


func _on_shop_button_pressed() -> void:
	# Stat updates for next round
	roundHealth = GameData.health
	GameData.shopTokens += 20
	GameData.currentRound += 1
	GameData.coinTotal = 0
	GameData.shopTokens += 20 + GameData.bonusTokens 
	SceneFader.changeScene("res://Scenes/GameScenes/shop.tscn")
