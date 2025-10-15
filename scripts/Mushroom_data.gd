extends Node

var mushrooms_selected: Array

var rols:  Array = ["dps", "healer", "tank"]
var affiliations: Array = ["fungus", "mold", "yeast"]
var types: Array = ["poison", "spread", "hallucinogen"]
var stats: Dictionary = {"dps": {"hp": 100, "def": 50, "atk": 25}, "tank": {"hp": 50, "def": 100, "atk": 15}, "healer": {"hp": 150, "def": 25, "atk": 5}}
var names: Array = GameData.names

var mushroom_role_sprites = {
	"dps": "res://assets/yeast-mushroom.png",
	"healer": "res://assets/fungus-mushroom.png",
	"tank": "res://assets/tank-mushroom.png",
	"locked": "res://assets/Blocked.png"
}

var mushroom_affiliation_sprites = {
	"fungus": "res://assets/fungus.png",
	"mold": "res://assets/mold.png",
	"yeast": "res://assets/yeast.png"
}

func create_order():
	return create_combinations()

func create_combinations() -> Array:
	var combinations: Array = []
	var index: int = 0
	
	for rol in rols:
		for affiliation in affiliations:
			for type in types:
				combinations.append(create_mushroom_info(index, rol, affiliation, type))
				index += 1
	
	return combinations

func create_mushroom_info(index: int, rol: String, affiliation: String, type: String) -> Array:
	var mushroom_info: Array
	return [rol, affiliation, type, setup_name(index), setup_stats(rol)]
	
func setup_name(index: int) -> String:
	for name in names:
		if name.id == index:
			return name.name
	
	return "mushroom"

func setup_stats(rol: String) -> Dictionary:
	return stats[rol]
