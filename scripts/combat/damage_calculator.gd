extends RefCounted
class_name DamageCalculator

static func calculate_damage(attacker: Mushroom, defender: Mushroom) -> Dictionary:
	var base_damage = attacker.damage
	
	var affiliation_mod = calculate_advantage_multiplier(
		attacker.affiliation,
		defender.affiliation,
		CombatStats.AFFILIATION_ADVANTAGES
	)
	var role_mod = calculate_advantage_multiplier(
		attacker.role,
		defender.role,
		CombatStats.ROLE_ADVANTAGES
	)
	var type_mod = calculate_advantage_multiplier(
		attacker.type,
		defender.type,
		CombatStats.TYPE_ADVANTAGES
	)
	
	var total_percentage = 1.0 + affiliation_mod + role_mod + type_mod
	var modified_damage = base_damage * total_percentage
	var final_damage = modified_damage * (100.0 / (100.0 + defender.defense))
	var damage_dealt = int(round(final_damage))
	
	var effectiveness_msg = get_effectiveness_message(total_percentage)
	
	return {
		"damage": damage_dealt,
		"effectiveness_message": effectiveness_msg,
		"percentage": total_percentage * 100,
		"affiliation_bonus": affiliation_mod,
		"role_bonus": role_mod,
		"type_bonus": type_mod
	}

static func calculate_heal(healer: Mushroom, healed: Mushroom) -> float:
	var heal = (healed.max_hp - healed.current_hp) / (5 - (healer.max_hp / 100))
	var total_healed = min(healed.max_hp, heal + healed.current_hp)
	return total_healed

static func calculate_advantage_multiplier(attacker_attr: String, defender_attr: String, advantages: Dictionary) -> float:
	var att = attacker_attr.to_lower()
	var def = defender_attr.to_lower()
	
	if advantages.has(att) and advantages[att] == def:
		return CombatStats.ADVANTAGE_MODIFIER
	
	if advantages.has(def) and advantages[def] == att:
		return -CombatStats.ADVANTAGE_MODIFIER
	
	return 0.0

static func get_effectiveness_message(total_percentage: float) -> String:
	var percentage_value = total_percentage * 100
	
	if percentage_value >= 160:
		return "It's super effective!"
	elif percentage_value >= 130:
		return "It's very effective!"
	elif percentage_value > 40 and percentage_value <= 70:
		return "It's not very effective..."
	elif percentage_value <= 40:
		return "It barely had any effect..."
	else:
		return ""
