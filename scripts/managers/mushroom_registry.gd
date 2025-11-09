extends Node

var unlocked_mushrooms: Array = [2]
var custom_names: Dictionary = {}
var care_stats: Dictionary = {}

var roles: Array = ["dps", "healer", "tank"]
var affiliations: Array = ["fungus", "mold", "yeast"]
var types: Array = ["poison", "spread", "hallucinogen"]

var total_mushrooms: int = roles.size() * affiliations.size() *  types.size() # 3 roles × 3 afiliaciones × 3 tipos

func is_unlocked(index: int) -> bool:
	return index in unlocked_mushrooms

func unlock_mushroom(index: int) -> void:
	if not is_unlocked(index):
		unlocked_mushrooms.append(index)

func get_custom_name(index: int) -> String:
	return custom_names.get(str(index), "Mushroom")

func set_custom_name(index: int, new_name: String) -> void:
	custom_names[str(index)] = new_name

func get_care_stats(index: int) -> Dictionary:
	var index_str = str(index)
	if care_stats.has(index_str):
		return care_stats[index_str]
	return {"added_hp": 0, "added_atk": 0, "added_def": 0, "energy": 100}

func set_care_stats(index: int, stats: Dictionary) -> void:
	care_stats[str(index)] = stats

# Generar todas las combinaciones posibles
func generate_all_combinations() -> Array:
	var combinations = []
	var index = 0
	
	for role in roles:
		for affiliation in affiliations:
			for type in types:
				var mushroom_data = {
					"index": index,
					"role": role,
					"affiliation": affiliation,
					"type": type,
					"name": get_custom_name(index),
					"stats": CombatStats.ROLE_BASE_STATS[role],
					"added_stats": get_care_stats(index),
					"unlocked": is_unlocked(index)
				}
				combinations.append(mushroom_data)
				index += 1
	
	return combinations
