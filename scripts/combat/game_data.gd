extends Node

var last_scene_name: String
var selected_level: int = 1
# los hongos principales del jugador son: nivel 1: [2], nivel 2: [2, 26] nivel 3: [2, 26, 13] nivel 4: [2, 26, 13, 18]

var mushrooms_unlock: Array = [2, 26, 13, 18]
var names: Dictionary = {}

var care_stats: Dictionary = {} 
var objects_amount: Dictionary = {"bags": 0, "headphones": 0, "pots": 0, "sponges": 0}

var money: int = 0


func save_data():
	pass

func increment_amount(type: String):
	objects_amount[type] += 1
