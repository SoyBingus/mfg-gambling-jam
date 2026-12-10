extends Node2D

var slotMachine = preload("res://Scenes/Gambling/slot.tscn").instantiate()


func _ready() -> void:
	var machine = slotMachine
	add_child(machine)
	machine.position = Vector2(13, 13)
