extends Node2D

func _ready():
	global.current_scene = "cliff_side"

func _on_cliffside_exitpoint_body_entered(body):
	if body.name == "player":
		get_tree().change_scene_to_file("res://scenes/world.tscn")
