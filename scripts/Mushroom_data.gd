extends Node

var mushrooms_selected: Array

var rols:  Array = ["dps", "healer", "tank"]
var affiliations: Array = ["fungus", "mold", "yeast"]
var types: Array = ["poison", "spread", "hallucinogen"]
var combat_stats: Dictionary = {"dps": {"hp": 20, "def": 20, "atk": 40}, "tank": {"hp": 20, "def": 40, "atk": 20}, "healer": {"hp": 40, "def": 20, "atk": 20}}
var added_stats: Dictionary = GameData.care_stats
var names: Dictionary = GameData.names
var total_mushrooms = rols.size() * affiliations.size() * types.size()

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
	return [rol, affiliation, type, setup_name(str(index)), setup_stats(rol), setup_added_stats(str(index))]
	
func setup_name(index: String) -> String:
	if index in names:
		return names[index]
	
	return "mushroom"

func setup_added_stats(id: String) -> Dictionary:
	if added_stats.size() > 0 and id in added_stats:
		return added_stats[id]
		
	return {"added_hp": 0, "added_atk": 0, "added_def": 0, "energy": 100}
	
func setup_stats(rol: String) -> Dictionary:
	return combat_stats[rol]

func add_name(index: String, new_name: String):
	names[index] = new_name

func get_mushroom_data(index: int, order: Array) -> Dictionary:
	var mushroom_info: Array = order[index]
	
	return {
		#El mushroom debe de tener las mismas caracteristicas que el guardado
		"index": index,
		"unlocked": index in GameData.mushrooms_unlock,
		"rol": mushroom_info[0],
		"affiliation": mushroom_info[1],
		"type": mushroom_info[2],
		"name": mushroom_info[3],
		"stats": mushroom_info[4],
		"added_stats": mushroom_info[5]
	}
