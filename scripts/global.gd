extends Node

var player_current_attack = false

var current_scene = "world" # world, town
var transition_scene = false

var player_exit_town_posx = 168
var player_exit_town_posy = 26
var player_start_posx = 141
var player_start_posy = 110

var game_first_loadin = true

func finish_changescene():
	#if transition_scene:
	transition_scene = false
	if current_scene == "world":
		current_scene = "town"
	else:
		current_scene = "world"
