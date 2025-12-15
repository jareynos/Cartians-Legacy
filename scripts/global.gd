extends Node

var current_scene := "world"
var game_first_loadin := true

var transition_scene := false

# World → Cliff
var player_start_posx := 160
var player_start_posy := 160

# Cliff → World
var player_exit_cliffside_posx := 160
var player_exit_cliffside_posy := 160

var player_current_attack := false
