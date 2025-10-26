# level_config_manager_updated.gd
# Actualizado con estrategias de IA específicas por enemigo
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
	# Enemigo simple con IA aleatoria
	var level_1_enemies = [
		create_enemy_config("Débil Champiñón", "fungus", "tank", "poison", 
			CombatStats.ROLE_BASE_STATS["tank"], "random")
	]
	var level_1 = LevelData.new(1, "Primer Encuentro", level_1_enemies)
	level_1.coins_reward = 200
	level_1.unlock_new_mushroom = true
	level_configurations[1] = level_1
	
	# Enemigos con estrategias diferentes
	var level_2_enemies = [
		create_enemy_config("Champiñón Salvaje", "fungus", "dps", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["dps"], "tactical"),  # IA táctica
		create_enemy_config("Hongo Venenoso", "mold", "healer", "poison", 
			CombatStats.ROLE_BASE_STATS["healer"], "weakest")  # Ataca al más débil
	]
	var level_2 = LevelData.new(2, "Dúo Peligroso", level_2_enemies)
	level_2.unlock_new_mushroom = true
	level_configurations[2] = level_2
	
	# Combinación de estrategias
	var level_3_enemies = [
		create_enemy_config("Guardián Levadura", "yeast", "tank", "spread", 
			CombatStats.ROLE_BASE_STATS["tank"], "healer_priority"),  # Prioriza healers
		create_enemy_config("Protector Seta", "fungus", "dps", "poison", 
			CombatStats.ROLE_BASE_STATS["dps"], "tactical"),
		create_enemy_config("Gran Moho", "mold", "dps", "poison", 
			CombatStats.ROLE_BASE_STATS["dps"], "weakest"),
	]
	var level_3 = LevelData.new(3, "Trío Equilibrado", level_3_enemies)
	level_configurations[3] = level_3
	
	# IA más inteligente
	var level_4_enemies = [
		create_enemy_config("Champiñón Veterano", "fungus", "tank", "spread", 
			CombatStats.ROLE_BASE_STATS["tank"], "tactical"),
		create_enemy_config("Moho Corrupto", "mold", "dps", "hallucinogen", 
			CombatStats.ROLE_BASE_STATS["dps"], "tactical")  # Ambos tácticos
	]
	var level_4 = LevelData.new(4, "Veteranos Corruptos", level_4_enemies)
	level_configurations[4] = level_4
	
	# Boss con IA inteligente
	var level_5_enemies = [
		create_enemy_config("Rey Levadura", "yeast", "tank", "spread", 
			CombatStats.ROLE_BASE_STATS["tank"], "tactical")  # Boss con mejor IA
	]
	var level_5 = LevelData.new(5, "El Rey Levadura", level_5_enemies)
	level_5.coins_reward = 75
	level_configurations[5] = level_5
	
	print("Configuraciones de nivel cargadas: ", level_configurations.keys())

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
