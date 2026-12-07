extends Node2D

var slotMachine = preload("res://Scenes/Gambling/slot.tscn")

func _ready() -> void:
	slotMachine.instantiate()
