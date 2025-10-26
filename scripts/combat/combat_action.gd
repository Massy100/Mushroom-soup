extends RefCounted
class_name CombatAction

var executor: Mushroom
var target: Mushroom

func execute() -> void:
	push_error("testing")

func get_action_name() -> String:
	return "Base Action"

# Ataque
class AttackAction extends CombatAction:
	func _init(p_executor: Mushroom, p_target: Mushroom):
		executor = p_executor
		target = p_target
	
	func execute() -> void:
		if not executor or not target:
			return
		
		var damage_result = DamageCalculator.calculate_damage(executor, target)
		target.take_damage(damage_result["damage"])
	
	func get_action_name() -> String:
		return executor.character_name + " attacks " + target.character_name

# Curación
class HealAction extends CombatAction:
	func _init(p_executor: Mushroom, p_target: Mushroom):
		executor = p_executor
		target = p_target
	
	func execute() -> void:
		if not executor or not target:
			return
		
		var heal_amount = DamageCalculator.calculate_heal(executor, target)
		target.heal(int(heal_amount))
	
	func get_action_name() -> String:
		return executor.character_name + " heals " + target.character_name
