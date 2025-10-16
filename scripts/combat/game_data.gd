extends Node

var last_scene_name: String
var selected_level: int = 1

var mushrooms_unlock: Array = [0, 1, 2, 10, 19, 12, 20, 26]
var names: Dictionary = {}

var care_stats: Dictionary = {} 
var objects_amount: Dictionary = {"bags": 10, "headphones": 10, "pots": 10, "sponges": 10}

func save_data():
	pass
