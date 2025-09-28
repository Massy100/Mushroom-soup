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
	var level_1_enemies = [
		create_enemy_config("Débil Champiñón", Mushroom.Affiliation.SETA, 60, Mushroom.Role.TANQUE, Mushroom.Type.VENENO)
	]
	var level_1 = LevelData.new(1, "Primer Encuentro", level_1_enemies)
	level_configurations[1] = level_1
	
	var level_2_enemies = [
		create_enemy_config("Champiñón Salvaje", Mushroom.Affiliation.SETA, 80, Mushroom.Role.DPS, Mushroom.Type.ALUCINOGENO),
		create_enemy_config("Hongo Venenoso", Mushroom.Affiliation.MOHO, 70, Mushroom.Role.CONTROLADOR, Mushroom.Type.VENENO)
	]
	var level_2 = LevelData.new(2, "Dúo Peligroso", level_2_enemies)
	level_configurations[2] = level_2
	
	var level_3_enemies = [
		create_enemy_config("Guardián Levadura", Mushroom.Affiliation.LEVADURA, 90, Mushroom.Role.TANQUE, Mushroom.Type.PROPAGACION),
		create_enemy_config("Protector Seta", Mushroom.Affiliation.SETA, 85, Mushroom.Role.DPS, Mushroom.Type.VENENO),
		create_enemy_config("Defensor Moho", Mushroom.Affiliation.MOHO, 95, Mushroom.Role.CONTROLADOR, Mushroom.Type.ALUCINOGENO)
	]
	var level_3 = LevelData.new(3, "Trío Equilibrado", level_3_enemies)
	level_configurations[3] = level_3
	
	var level_4_enemies = [
		create_enemy_config("Champiñón Veterano", Mushroom.Affiliation.SETA, 120, Mushroom.Role.TANQUE, Mushroom.Type.PROPAGACION),
		create_enemy_config("Moho Corrupto", Mushroom.Affiliation.MOHO, 110, Mushroom.Role.DPS, Mushroom.Type.ALUCINOGENO)
	]
	var level_4 = LevelData.new(4, "Veteranos Corruptos", level_4_enemies)
	level_configurations[4] = level_4
	
	var level_5_enemies = [
		create_enemy_config("Rey Levadura", Mushroom.Affiliation.LEVADURA, 200, Mushroom.Role.CONTROLADOR, Mushroom.Type.PROPAGACION)
	]
	var level_5 = LevelData.new(5, "El Rey Levadura", level_5_enemies)
	level_configurations[5] = level_5
	
	print("Configuraciones de nivel cargadas: ", level_configurations.keys())

func create_enemy_config(name: String, affiliation: Mushroom.Affiliation, hp: int, role: Mushroom.Role, type: Mushroom.Type) -> EnemyConfig:
	var config = EnemyConfig.new(name, affiliation, hp)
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
		EnemyConfig.new("Enemigo Genérico", Mushroom.Affiliation.SETA, 100)
	]
	return LevelData.new(level_number, "Nivel " + str(level_number), default_enemies)

static func level_exists(level_number: int) -> bool:
	return instance and instance.level_configurations.has(level_number)

static func get_max_level() -> int:
	if instance:
		var keys = instance.level_configurations.keys()
		return keys.max() if keys.size() > 0 else 0
	return 0
