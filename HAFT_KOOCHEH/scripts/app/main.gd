extends Node2D

func _ready() -> void:
	$UI/PlayButton.pressed.connect(_start_game)
	$UI/QuitButton.pressed.connect(_quit_game)

func _start_game() -> void:
	get_tree().change_scene_to_file("res://scenes/gameplay/bazaar_vertical_slice.tscn")

func _quit_game() -> void:
	get_tree().quit()
