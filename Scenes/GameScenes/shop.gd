extends Control

# Shop buyable buttons
@onready var buttonOne = $PurchaseContainer/P1Table/Purchase1
@onready var buttonTwo = $PurchaseContainer/P2Table/Purchase2
@onready var buttonThree = $PurchaseContainer/P3Table/Purchase3
@onready var buttons = [buttonOne, buttonTwo, buttonThree]   # NEW

# Shop cost
@onready var costOne = $PurchaseContainer/P1Table/Cost
@onready var costTwo = $PurchaseContainer/P2Table/Cost
@onready var costThree = $PurchaseContainer/P3Table/Cost

# Shop description
@onready var descOne = $PurchaseContainer/P1Table/Desc
@onready var descTwo = $PurchaseContainer/P2Table/Desc
@onready var descThree = $PurchaseContainer/P3Table/Desc

# Stats
@onready var money = $StatContainer/Money
@onready var score = $StatContainer/Score
@onready var message = $Message  

@onready var cashSound = $CashChing
var stock = []

func _ready() -> void:
	# Keep purchased upgrades out of shop
	var shopIds = []
	for id in GameData.UPGRADES.keys():
		if not GameData.ownedUpgrades.has(id):
			shopIds.append(id)
	shopIds.shuffle()
	# stock is stored as an Array
	stock = shopIds.slice(0, 3)
	
	# Hide tables that have nothing to sell
	if stock.size() < 3:
		$PurchaseContainer/P3Table.visible = false
	if stock.size() < 2:
		$PurchaseContainer/P2Table.visible = false
	if stock.size() < 1:
		$PurchaseContainer/P1Table.visible = false
	
	# Each group only runs if that slot exists
	if stock.size() > 0:
		buttonOne.text = GameData.UPGRADES[stock[0]]["name"]
		costOne.text = str(GameData.UPGRADES[stock[0]]["cost"])
		descOne.text = GameData.UPGRADES[stock[0]]["desc"]
	if stock.size() > 1:
		buttonTwo.text = GameData.UPGRADES[stock[1]]["name"]
		costTwo.text = str(GameData.UPGRADES[stock[1]]["cost"])
		descTwo.text = GameData.UPGRADES[stock[1]]["desc"]
	if stock.size() > 2:
		buttonThree.text = GameData.UPGRADES[stock[2]]["name"]
		costThree.text = str(GameData.UPGRADES[stock[2]]["cost"])
		descThree.text = GameData.UPGRADES[stock[2]]["desc"]
	
func _process(_delta: float) -> void:
	# Display stats
	money.text = ("Coins: " + str(GameData.shopTokens))
	
# Checks item prices and passes if its too expensive
func priceCheck(itemPrice) -> bool:
	if GameData.shopTokens - itemPrice < 0:
		print("Cannot afford")
		showMessage("Can't afford that!") 
		return false
	else:
		GameData.shopTokens -= itemPrice
		return true

func showMessage(text: String) -> void:
	message.text = text
	message.modulate.a = 1.0
	var tween = create_tween()
	tween.tween_interval(1.0)
	tween.tween_property(message, "modulate:a", 0.0, 0.5)

	
func _on_temp_pressed() -> void:
	print("Next Gamble")
	SceneFader.changeScene("res://Scenes/Gambling/slot.tscn")
	
# Checks item and if you can purchase, then appends to owned and applies the perm upgrade if applicable
func purchaseLogic(number):
	var id = stock[number]
	var item = GameData.UPGRADES[id]
	
	if GameData.ownedUpgrades.has(id):
		showMessage("Already owned!")
		return
	if priceCheck(item["cost"]):
		cashSound.play()
		GameData.ownedUpgrades.append(id)  
		permUpgrade(id)
		buttons[number].text = "SOLD"       
		buttons[number].disabled = true     
		print("item purchased: ", item)
		
# All permanent upgrades are applied here
func permUpgrade(id: String) -> void:
	match id:
		# Health
		"pacemaker":
			GameData.health += 1
		"resucitation":
			GameData.health += 2
			
		# Coins
		"machine_vulture":
			GameData.bonusCoins += 5
		"loose_change":
			GameData.bonusCoins += 2
			
		# Mult
		"hip_replacement":
			GameData.bonusMultiplier += 2
		"double_down":
			GameData.bonusMultiplier += 1
			
		# Tokens
		"tax_refund":
			GameData.bonusTokens += 10
			
# Purchases button one item and adds it to ownedUpgrades
func _on_purchase_1_pressed() -> void:
	var number = 0
	purchaseLogic(number)

func _on_purchase_2_pressed() -> void:
	var number = 1
	purchaseLogic(number)


func _on_purchase_3_pressed() -> void:
	var number = 2
	purchaseLogic(number)
