extends Node

static var instance: Node
var level_configurations: Dictionary = {}

func _ready():
	if instance == null:
		instance = self
		setup_level_configurations()
	else:
		queue_free()

func setup_level_configurations():
	# ---------------------------------- Level 1 ----------------------------------
	# Enemigo simple con IA aleatoria
	var level_1_enemies = [
		create_enemy_config("Spore Healer", "mold", "healer", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["healer"], "random")
	]
	var level_1 = LevelData.new(1, "First Combat", level_1_enemies)
	level_1.coins_reward = 125
	level_1.unlock_new_mushroom = true
	level_1.mushroom_to_unlock = 3
	level_configurations[1] = level_1
	
	
	# ---------------------------------- Level 2 ----------------------------------
	# Enemigos con estrategias diferentes
	var level_2_enemies = [
		create_enemy_config("Spore Healer", "mold", "healer", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["healer"], "tactical"),  # IA táctica
		create_enemy_config("Venomstrike Fungus", "fungus", "dps", "poison", 
			CombatStats.ROLE_BASE_STATS["dps"], "weakest")  # Ataca al más débil
	]
	var level_2 = LevelData.new(2, "Dangerous Duo", level_2_enemies)
	level_2.coins_reward = 150
	level_2.unlock_new_mushroom = true
	level_2.mushroom_to_unlock = 26
	level_configurations[2] = level_2
	
	# ---------------------------------- Level 3 ----------------------------------
	# Nivel 3 con enemigos aleatorios
	var level_3_enemies = [
		create_enemy_config("Spore Healer", "mold", "healer", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["healer"], "tactical"),
		create_enemy_config("Venomstrike Fungus", "fungus", "dps", "poison", 
			CombatStats.ROLE_BASE_STATS["dps"], "tactical"),
		create_enemy_config("Yeast Wall", "yeast", "tank", "spread", 
			CombatStats.ROLE_BASE_STATS["tank"], "weakest")
	]
	var level_3 = LevelData.new(3, "Mystic Grove", level_3_enemies)
	level_3.unlock_new_mushroom = true
	level_3.mushroom_to_unlock = 13
	level_3.coins_reward = 175
	level_configurations[3] = level_3

	
	# ---------------------------------- Level 4 ----------------------------------
# Nivel 4 con enemigos aleatorios
	var level_4_enemies = [
		create_enemy_config("Spore Healer", "mold", "healer", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["healer"], "tactical"),
		create_enemy_config("Venomstrike Fungus", "fungus", "dps", "poison", 
			CombatStats.ROLE_BASE_STATS["dps"], "weakest"),
		create_enemy_config("Yeast Wall", "yeast", "tank", "spread", 
			CombatStats.ROLE_BASE_STATS["tank"], "random"),
		create_enemy_config("Yeast Care", "yeast", "healer", "spread", 
			CombatStats.ROLE_BASE_STATS["healer"], "random")
	]
	var level_4 = LevelData.new(4, "Chaotic Bloom", level_4_enemies)
	level_4.coins_reward = 200
	level_4.unlock_new_mushroom = true
	level_4.mushroom_to_unlock = 18
	level_configurations[4] = level_4
# ---------------------------------- Level 5 ----------------------------------
	var level_5_enemies = [
		create_enemy_config("Rey Levadura", "yeast", "tank", "spread", 
			CombatStats.ROLE_BASE_STATS["tank"], "tactical"),  # Boss con mejor IA
		create_enemy_config("Venom Mold", "mold", "dps", "poison", 
			CombatStats.ROLE_BASE_STATS["dps"], "weakest"),
		create_enemy_config("Hallucinogen Yeast", "yeast", "healer", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["healer"], "random"),
		create_enemy_config("Spread Cap", "fungus", "tank", "spread", 
			CombatStats.ROLE_BASE_STATS["tank"], "random"),
		create_enemy_config("Dream Mold Guard", "mold", "tank", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["tank"], "random")
	]
	var level_5 = LevelData.new(5, "Quad Challenge", level_5_enemies)
	level_5.unlock_new_mushroom = false
	level_5.coins_reward = 200

	level_configurations[5] = level_5

# ---------------------------------- Level 6 ----------------------------------
	var level_6_enemies = [
		create_enemy_config("Venom Yeast", "yeast", "dps", "poison", 
			CombatStats.ROLE_BASE_STATS["dps"], "healer_priority"),
		create_enemy_config("Hallucinogen Cap", "fungus", "healer", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["healer"], "healer_priority"),
		create_enemy_config("Spread Mold", "mold", "tank", "spread", 
			CombatStats.ROLE_BASE_STATS["tank"], "healer_priority"),
		create_enemy_config("Venom Yeast Healer", "yeast", "healer", "poison", 
			CombatStats.ROLE_BASE_STATS["healer"], "healer_priority")
	]
	var level_6 = LevelData.new(6, "Crossed Paths", level_6_enemies)
	level_6.unlock_new_mushroom = false
	level_6.coins_reward = 200

	level_configurations[6] = level_6

# ---------------------------------- Level 7 ----------------------------------
	var level_7_enemies = [
		create_enemy_config("Mindbloom Shroom", "fungus", "dps", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["dps"], "tactical"),
		create_enemy_config("Sporeguard Yeast", "yeast", "tank", "spread", 
			CombatStats.ROLE_BASE_STATS["tank"], "tactical"),
		create_enemy_config("Moldreaver", "mold", "dps", "spread", 
			CombatStats.ROLE_BASE_STATS["dps"], "random"),
		create_enemy_config("Venomcap Cleric", "fungus", "healer", "poison", 
			CombatStats.ROLE_BASE_STATS["healer"], "random")
	]
	var level_7 = LevelData.new(7, "The Blooming Depths", level_7_enemies)
	level_7.unlock_new_mushroom = true
	level_configurations[7] = level_7

# ---------------------------------- Level 8 ----------------------------------
	var level_8_enemies = [
		create_enemy_config("Toxic Husk", "yeast", "tank", "poison", 
			CombatStats.ROLE_BASE_STATS["tank"], "random"),
		create_enemy_config("Sporeflinger", "fungus", "dps", "spread", 
			CombatStats.ROLE_BASE_STATS["dps"], "random"),
		create_enemy_config("Dreamrot Healer", "mold", "healer", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["healer"], "random"),
		create_enemy_config("Sapbloom Nurse", "yeast", "healer", "spread", 
			CombatStats.ROLE_BASE_STATS["healer"], "random")
	]
	var level_8 = LevelData.new(8, "Toxic Bloom", level_8_enemies)
	level_8.unlock_new_mushroom = false
	level_configurations[8] = level_8

# ---------------------------------- Level 9 ----------------------------------
	var level_9_enemies = [
		create_enemy_config("Sporeshine Medic", "fungus", "healer", "spread", 
			CombatStats.ROLE_BASE_STATS["healer"], "healer-priority"),
		create_enemy_config("Venom Husk", "mold", "tank", "poison", 
			CombatStats.ROLE_BASE_STATS["tank"], "tactical"),
		create_enemy_config("Mindveil Stalker", "yeast", "dps", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["dps"], "tactical"),
		create_enemy_config("Toxcap Stinger", "fungus", "dps", "poison", 
			CombatStats.ROLE_BASE_STATS["dps"], "tactical")
	]
	var level_9 = LevelData.new(9, "Hallucination Grove", level_9_enemies)
	level_9.unlock_new_mushroom = false
	level_configurations[9] = level_9

# ---------------------------------- Level 10 ----------------------------------
	var level_10_enemies = [
		create_enemy_config("Rotwarden", "mold", "tank", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["tank"], "tactical"),
		create_enemy_config("Venomveil Healer", "fungus", "healer", "poison", 
			CombatStats.ROLE_BASE_STATS["healer"], "tactical"),
		create_enemy_config("Sporebastion", "yeast", "tank", "spread", 
			CombatStats.ROLE_BASE_STATS["tank"], "weakest"),
		create_enemy_config("Toxin Reaper", "mold", "dps", "poison", 
			CombatStats.ROLE_BASE_STATS["dps"], "healer-priority")
	]
	var level_10 = LevelData.new(10, "Spore Cataclysm", level_10_enemies)
	level_10.unlock_new_mushroom = true
	level_configurations[10] = level_10

# ---------------------------------- Level 11 ----------------------------------
	var level_11_enemies = [
		create_enemy_config("Dreamcap Slayer", "fungus", "dps", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["dps"], "random"),
		create_enemy_config("Sporemender", "mold", "healer", "spread", 
			CombatStats.ROLE_BASE_STATS["healer"], "random"),
		create_enemy_config("Venomspore Guardian", "yeast", "tank", "poison", 
			CombatStats.ROLE_BASE_STATS["tank"], "random"),
		create_enemy_config("Mindcap Priest", "fungus", "healer", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["healer"], "random")
	]
	var level_11 = LevelData.new(11, "Chaos Quartet", level_11_enemies)
	level_11.unlock_new_mushroom = false
	level_configurations[11] = level_11

# ---------------------------------- Level 12 ----------------------------------
	var level_12_enemies = [
		create_enemy_config("Toxbloom Striker", "yeast", "dps", "poison", 
			CombatStats.ROLE_BASE_STATS["dps"], "random"),
		create_enemy_config("Sporehide Titan", "fungus", "tank", "spread", 
			CombatStats.ROLE_BASE_STATS["tank"], "random"),
		create_enemy_config("Venomroot Acolyte", "mold", "healer", "poison", 
			CombatStats.ROLE_BASE_STATS["healer"], "random"),
		create_enemy_config("Myco Nurse", "yeast", "healer", "spread", 
			CombatStats.ROLE_BASE_STATS["healer"], "random")
	]
	var level_12 = LevelData.new(12, "Balanced Skirmish", level_12_enemies)
	level_12.unlock_new_mushroom = false
	level_configurations[12] = level_12

# ---------------------------------- Level 13 ----------------------------------
	var level_13_enemies = [
		create_enemy_config("Sporefang", "mold", "dps", "spread", 
			CombatStats.ROLE_BASE_STATS["dps"], "random"),
		create_enemy_config("Dreambrew Colossus", "yeast", "tank", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["tank"], "random"),
		create_enemy_config("Toxic Mycelord", "fungus", "tank", "poison", 
			CombatStats.ROLE_BASE_STATS["tank"], "random"),
		create_enemy_config("Hallumender", "mold", "healer", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["healer"], "random")
	]
	var level_13 = LevelData.new(13, "The Mycelium War", level_13_enemies)
	level_13.unlock_new_mushroom = true
	level_configurations[13] = level_13

# ---------------------------------- Level 14 ----------------------------------
	var level_14_enemies = [
		create_enemy_config("Toxin Apostle", "yeast", "healer", "poison", 
			CombatStats.ROLE_BASE_STATS["healer"], "random"),
		create_enemy_config("Bloomreaver", "fungus", "dps", "spread", 
			CombatStats.ROLE_BASE_STATS["dps"], "random"),
		create_enemy_config("Dreamrot Guardian", "mold", "tank", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["tank"], "random"),
		create_enemy_config("Pustule Lord", "yeast", "tank", "poison", 
			CombatStats.ROLE_BASE_STATS["tank"], "random")
	]
	var level_14 = LevelData.new(14, "The Rotting Choir", level_14_enemies)
	level_14.unlock_new_mushroom = false
	level_configurations[14] = level_14

# ---------------------------------- Level 15 ----------------------------------
	var level_15_enemies = [
		create_enemy_config("Dreamhelm Bulwark", "fungus", "tank", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["tank"], "random"),
		create_enemy_config("Toxmender", "mold", "healer", "poison", 
			CombatStats.ROLE_BASE_STATS["healer"], "random"),
		create_enemy_config("Sporeblade", "yeast", "dps", "spread", 
			CombatStats.ROLE_BASE_STATS["dps"], "random"),
		create_enemy_config("Venomveil Cleric", "fungus", "healer", "poison", 
			CombatStats.ROLE_BASE_STATS["healer"], "random")
	]
	var level_15 = LevelData.new(15, "Chaos Storm", level_15_enemies)
	level_15.unlock_new_mushroom = false
	level_configurations[15] = level_15

# ---------------------------------- Level 16 ----------------------------------
	var level_16_enemies = [
		create_enemy_config("Mindspore Sage", "yeast", "dps", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["dps"], "tactical"),
		create_enemy_config("Venomlash", "fungus", "dps", "poison", 
			CombatStats.ROLE_BASE_STATS["dps"], "weakest"),
		create_enemy_config("Sporeweaver", "mold", "healer", "spread", 
			CombatStats.ROLE_BASE_STATS["healer"], "tactical"),
		create_enemy_config("Toxic Husk Prime", "yeast", "tank", "poison", 
			CombatStats.ROLE_BASE_STATS["tank"], "tactical")
	]
	var level_16 = LevelData.new(16, "The Final Mycelium", level_16_enemies)
	level_16.unlock_new_mushroom = true
	level_configurations[16] = level_16



# ---------------------------------- Configuraciones ----------------------------------

	print("Configuraciones de nivel cargadas: ", level_configurations.keys())

@warning_ignore("shadowed_variable_base_class")
func create_enemy_config(name: String, affiliation: String, role: String, type: String, 
						stats: Dictionary, ai_strategy: String = "random") -> EnemyConfig:
	var config = EnemyConfig.new(name, affiliation, stats["hp"], ai_strategy)
	config.role = role
	config.type = type
	return config

static func get_level_config(level_number: int) -> LevelData:
	if instance and instance.level_configurations.has(level_number):
		return instance.level_configurations[level_number]
	
	print("¡Advertencia! Nivel ", level_number, " no encontrado.")
	return create_default_level(level_number)

static func create_default_level(level_number: int) -> LevelData:
	var default_enemies = [
		EnemyConfig.new("Enemigo Genérico", "fungus", 100, "random")
	]
	return LevelData.new(level_number, "Nivel " + str(level_number), default_enemies)

static func level_exists(level_number: int) -> bool:
	return instance and instance.level_configurations.has(level_number)

static func get_max_level() -> int:
	if instance:
		var keys = instance.level_configurations.keys()
		return keys.max() if keys.size() > 0 else 0
	return 0
