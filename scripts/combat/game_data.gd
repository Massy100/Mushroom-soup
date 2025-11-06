extends Node

var last_scene_name: String
var selected_level: int = 1
var max_level: int = 1
var mushrooms_selected: Array = []
var max_amount_mushrooms: int

var objects_amount: Dictionary = {
	"bags": 0,
	"headphones": 0,
	"pots": 0,
	"sponges": 0
}

var money: int = 10000

func save_data():
	SaveManager.save_game()

func increment_amount(type: String):
	if objects_amount.has(type):
		objects_amount[type] += 1

func unlock_next_level():
	max_level += 1
	selected_level += 1
	save_data()
