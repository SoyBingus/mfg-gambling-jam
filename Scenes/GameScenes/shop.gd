extends Control

@onready var buttonOne = $PurchaseContainer/Purchase1
@onready var buttonTwo = $PurchaseContainer/Purchase2
@onready var buttonThree = $PurchaseContainer/Purchase3

var stock = []

func _ready() -> void:
	var ids = GameData.UPGRADES.keys()
	# Shuffle then take the first 4 ids
	ids.shuffle()
	# stock is stored as an Array
	stock = ids.slice(0, 3)
	buttonOne.text = GameData.UPGRADES[stock[0]]["name"]
	buttonTwo.text = GameData.UPGRADES[stock[1]]["name"]
	buttonThree.text = GameData.UPGRADES[stock[2]]["name"]

func _process(_delta: float) -> void:
	pass
	
# Checks item prices and passes if its too expensive
func priceCheck(itemPrice) -> bool:
	if GameData.shopTokens - itemPrice < 0:
		print("Cannot afford")
		return false
	else:
		GameData.shopTokens -= itemPrice
		return true
	
func _on_temp_pressed() -> void:
	print("poop haha")
	get_tree().change_scene_to_file("res://Scenes/Gambling/slot.tscn")

# Purchases button one item and adds it to ownedUpgrades
func _on_purchase_1_pressed() -> void:
	if priceCheck(GameData.UPGRADES[stock[0]]["cost"]):
		var item = GameData.UPGRADES[stock[0]]
		GameData.ownedUpgrades.append(item)
		print("item purchased: ", item)

func _on_purchase_2_pressed() -> void:
	if priceCheck(GameData.UPGRADES[stock[1]]["cost"]):
		var item = GameData.UPGRADES[stock[1]]
		GameData.ownedUpgrades.append(item)
		print("item purchased: ", item)


func _on_purchase_3_pressed() -> void:
	if priceCheck(GameData.UPGRADES[stock[2]]["cost"]):
		var item = GameData.UPGRADES[stock[2]]
		GameData.ownedUpgrades.append(item)
		print("item purchased: ", item)
