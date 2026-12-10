extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# Straight to playing again
func _on_play_again_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/GameScenes/main.tscn")

# Quits to main menu
func _on_quit_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/GameScenes/mainmenu.tscn")
