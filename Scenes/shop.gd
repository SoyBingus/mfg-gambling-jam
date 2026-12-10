extends Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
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
	get_tree().change_scene_to_file("res://Scenes/main.tscn")


func _on_purchase_1_pressed() -> void:
	# Increases max health
	# Temporary as im not sure how the shop will function, so serves as a test
	var itemPrice = 10
	if priceCheck(itemPrice):
		GameData.health += 1
		print(GameData.health)
