extends Node

var actual_health: int 
var actual_happiness: int 
var actual_rest: int 
var actual_clean: int 

func set_new_health(health: int):
	actual_health = health

func set_new_happiness(happiness: int):
	actual_happiness = happiness

func set_new_rest(rest: int):
	actual_rest = rest

func set_new_clean(clean: int):
	actual_clean = clean

func set_stats(index: String, mushroom_stats: Dictionary):
	print(actual_rest)
	set_new_stats(mushroom_stats)
	print(actual_rest)
	var stats = create_stats()
	MushroomRegistry.set_care_stats(int(index), stats)
	reset_actual_stats()

func set_new_stats(mushroom_stats: Dictionary):
	set_new_health(actual_health + mushroom_stats.added_hp)
	set_new_happiness(actual_happiness + mushroom_stats.added_atk)
	set_new_clean(actual_clean + mushroom_stats.added_def)
	set_new_rest(actual_rest + mushroom_stats.energy)

func reset_actual_stats():
	set_new_health(0)
	set_new_happiness(0)
	set_new_rest(0)
	set_new_clean(0)

func create_stats() -> Dictionary:
	return {
		"added_hp": actual_health,
		"added_atk": actual_happiness,
		"added_def": actual_clean,
		"energy": actual_rest
	}
