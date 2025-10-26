extends RefCounted
class_name EnemyAIStrategy

# Método base que todas las clases implementan
func select_target(ai_mushroom: Mushroom, available_targets: Array) -> Mushroom:
	push_error("select_target debe ser implementado por la estrategia concreta")
	return null

func get_strategy_name() -> String:
	return "Base Strategy"

# Ataque Aleatorio Simple
class RandomTargetStrategy extends EnemyAIStrategy:
	func select_target(ai_mushroom: Mushroom, available_targets: Array) -> Mushroom:
		if available_targets.is_empty():
			return null
		return available_targets[randi() % available_targets.size()]
	
	func get_strategy_name() -> String:
		return "Random Attack"

# Ataque al más débil
class WeakestTargetStrategy extends EnemyAIStrategy:
	func select_target(ai_mushroom: Mushroom, available_targets: Array) -> Mushroom:
		if available_targets.is_empty():
			return null
		
		var weakest = available_targets[0]
		for target in available_targets:
			if target.current_hp < weakest.current_hp:
				weakest = target
		return weakest
	
	func get_strategy_name() -> String:
		return "Weakest Target"

# Ataque al más fuerte
class StrongestTargetStrategy extends EnemyAIStrategy:
	func select_target(ai_mushroom: Mushroom, available_targets: Array) -> Mushroom:
		if available_targets.is_empty():
			return null
		
		var strongest = available_targets[0]
		for target in available_targets:
			if target.damage > strongest.damage:
				strongest = target
		return strongest
	
	func get_strategy_name() -> String:
		return "Strongest Target"

# Ataque táctico (considera ventajas)
class TacticalTargetStrategy extends EnemyAIStrategy:
	func select_target(ai_mushroom: Mushroom, available_targets: Array) -> Mushroom:
		if available_targets.is_empty():
			return null
		
		var best_target = available_targets[0]
		var best_score = calculate_target_score(ai_mushroom, best_target)
		
		for target in available_targets:
			var score = calculate_target_score(ai_mushroom, target)
			if score > best_score:
				best_score = score
				best_target = target
		
		return best_target
	
	func calculate_target_score(attacker: Mushroom, target: Mushroom) -> float:
		var score = 0.0
		
		# Ventaja de tipo
		if has_type_advantage(attacker.type, target.type):
			score += 3.0
		
		# Ventaja de afiliación
		if has_affiliation_advantage(attacker.affiliation, target.affiliation):
			score += 2.0
		
		# Ventaja de rol
		if has_role_advantage(attacker.role, target.role):
			score += 2.0
		
		# Preferir objetivos con poca vida
		var hp_percentage = float(target.current_hp) / float(target.max_hp)
		score += (1.0 - hp_percentage) * 2.0
		
		return score
	
	func has_type_advantage(attacker_type: String, defender_type: String) -> bool:
		var advantages = CombatStats.TYPE_ADVANTAGES
		return advantages.has(attacker_type.to_lower()) and advantages[attacker_type.to_lower()] == defender_type.to_lower()
	
	func has_affiliation_advantage(attacker_aff: String, defender_aff: String) -> bool:
		var advantages = CombatStats.AFFILIATION_ADVANTAGES
		return advantages.has(attacker_aff.to_lower()) and advantages[attacker_aff.to_lower()] == defender_aff.to_lower()
	
	func has_role_advantage(attacker_role: String, defender_role: String) -> bool:
		var advantages = CombatStats.ROLE_ADVANTAGES
		return advantages.has(attacker_role.to_lower()) and advantages[attacker_role.to_lower()] == defender_role.to_lower()
	
	func get_strategy_name() -> String:
		return "Tactical Attack"

# Ataque al healers primero
class HealerPriorityStrategy extends EnemyAIStrategy:
	func select_target(ai_mushroom: Mushroom, available_targets: Array) -> Mushroom:
		if available_targets.is_empty():
			return null
		
		# Buscar healers
		for target in available_targets:
			if target.role == "healer":
				return target
		
		# Si no hay healers, atacar al más débil
		var weakest_strategy = WeakestTargetStrategy.new()
		return weakest_strategy.select_target(ai_mushroom, available_targets)
	
	func get_strategy_name() -> String:
		return "Healer Priority"

# Crear estrategias según el parámetro recibido por el hongo
static func create_strategy(strategy_type: String) -> EnemyAIStrategy:
	match strategy_type.to_lower():
		"random":
			return RandomTargetStrategy.new()
		"weakest":
			return WeakestTargetStrategy.new()
		"strongest":
			return StrongestTargetStrategy.new()
		"tactical":
			return TacticalTargetStrategy.new()
		"healer_priority":
			return HealerPriorityStrategy.new()
		_:
			push_warning("Estrategia desconocida: " + strategy_type + ". Usando random.")
			return RandomTargetStrategy.new()
