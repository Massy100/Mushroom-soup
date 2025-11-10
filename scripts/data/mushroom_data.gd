class_name MushroomData
extends Resource

enum Role { DPS, HEALER, TANK }
enum Affiliation { FUNGUS, MOLD, YEAST }
enum Type { POISON, SPREAD, HALLUCINOGEN }

# Datos básicos
@export var mushroom_name: String = "Mushroom"
@export var role: Role
@export var affiliation: Affiliation
@export var type: Type
@export var index: int = -1

# Stats base (calculados por el Factory)
@export var base_hp: float
@export var base_defense: float
@export var base_attack: float

# Stats adicionales del jugador (del sistema de cuidado)
@export var added_hp: float = 0.0
@export var added_attack: float = 0.0
@export var added_defense: float = 0.0
@export var energy: int = 100

# Estado del hongo
@export var is_unlocked: bool = false
@export var is_ally: bool = true

# Sprites
var base_sprite_path: String
var affiliation_sprite_path: String
var type_sprite_path: String

var weapon_sprite_path: String

# Métodos para obtener stats totales
func get_total_hp() -> float:
	return base_hp + added_hp

func get_total_defense() -> float:
	return base_defense + added_defense

func get_total_attack() -> float:
	return base_attack + added_attack

# Convertir enums a strings para compatibilidad con código existente
func get_role_string() -> String:
	match role:
		Role.DPS: return "dps"
		Role.HEALER: return "healer"
		Role.TANK: return "tank"
		_: return "dps"

func get_affiliation_string() -> String:
	match affiliation:
		Affiliation.FUNGUS: return "fungus"
		Affiliation.MOLD: return "mold"
		Affiliation.YEAST: return "yeast"
		_: return "fungus"

func get_type_string() -> String:
	match type:
		Type.POISON: return "poison"
		Type.SPREAD: return "spread"
		Type.HALLUCINOGEN: return "hallucinogen"
		_: return "poison"
