extends RefCounted
class_name TurnManager

var turn_order: Array = []
var current_turn_index: int = -1

signal turn_changed(current_mushroom: Mushroom)

func initialize(ally_mushrooms: Array, enemy_mushrooms: Array):
	turn_order.clear()
	current_turn_index = -1
	
	var active_allies = ally_mushrooms.filter(func(m): return m.is_active)
	turn_order = active_allies + enemy_mushrooms

func get_current_mushroom() -> Mushroom:
	if current_turn_index >= 0 and current_turn_index < turn_order.size():
		return turn_order[current_turn_index]
	return null

func next_turn() -> Mushroom:
	var attempts = 0
	var max_attempts = turn_order.size()
	
	while attempts < max_attempts:
		current_turn_index = (current_turn_index + 1) % turn_order.size()
		var current_mushroom = turn_order[current_turn_index]
		
		if current_mushroom.is_alive() and current_mushroom.is_active:
			turn_changed.emit(current_mushroom)
			return current_mushroom
		
		attempts += 1
	
	return null

func replace_mushroom(old_mushroom: Mushroom, new_mushroom: Mushroom):
	var index = turn_order.find(old_mushroom)
	if index != -1:
		turn_order[index] = new_mushroom

func remove_mushroom(mushroom: Mushroom):
	var index = turn_order.find(mushroom)
	if index != -1:
		turn_order.remove_at(index)
		if current_turn_index >= index:
			current_turn_index = max(0, current_turn_index - 1)

func get_turn_count() -> int:
	return turn_order.size()
