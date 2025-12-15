extends Node2D

func _ready():
	# Identify the current scene
	global.current_scene = "cliff_side"
	global.transition_scene = false


func _on_cliffside_exitpoint_body_entered(body):
	if body.has_method("player"):
		# Save the player's exit position BEFORE leaving
		global.player_exit_cliffside_posx = body.global_position.x
		global.player_exit_cliffside_posy = body.global_position.y

		# Change scene ONCE
		get_tree().change_scene_to_file("res://scenes/world.tscn")
