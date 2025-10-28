extends Node

var actual_health: int
var actual_happiness: int
var actual_rest: int = 100
var actual_clean: int

func set_new_health(health: int):
	actual_health = health

func set_new_happiness(happiness: int):
	actual_happiness = happiness

func set_new_rest(rest: int):
	actual_rest = rest

func set_new_clean(clean: int):
	actual_clean = clean

func add_stats(index: String):
	var stats = save_stats()
	MushroomRegistry.set_care_stats(int(index), stats)

func save_stats() -> Dictionary:
	return {
		"added_hp": actual_health,
		"added_atk": actual_happiness,
		"added_def": actual_clean,
		"energy": actual_rest
	}

func reset_stats():
	actual_health = 0
	actual_happiness = 0
	actual_rest = 100
	actual_clean = 0
