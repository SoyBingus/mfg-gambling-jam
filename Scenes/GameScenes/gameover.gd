extends Control

func _ready() -> void:
	pass

func dataReset():
	GameData.requiredAmount = 0
	GameData.coinTotal = 0
	GameData.health= 5
	GameData.score= 0

	GameData.bonusMultiplier = 0
	GameData.bonusCoins = 0
	GameData.bonusTokens = 0 
		
	GameData.shopTokens = 0
	GameData.ownedUpgrades.clear()

	GameData.currentRound = 1
# Straight to playing again
func _on_play_again_pressed() -> void:
	dataReset()
	SceneFader.changeScene("res://Scenes/Gambling/slot.tscn")

# Quits to main menu
func _on_quit_pressed() -> void:
	dataReset()
	SceneFader.changeScene("res://Scenes/GameScenes/mainmenu.tscn")
