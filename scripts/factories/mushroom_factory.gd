class_name MushroomFactory
extends Node

# Stats base según el rol
const ROLE_STATS = {
	MushroomData.Role.DPS: {
		"hp": 100.0,
		"defense": 40.0,
		"attack": 70.0
	},
	MushroomData.Role.HEALER: {
		"hp": 125.0,
		"defense": 50.0,
		"attack": 50.0
	},
	MushroomData.Role.TANK: {
		"hp": 150.0,
		"defense": 80.0,
		"attack": 40.0
	}
}

# Modificadores según afiliación
const AFFILIATION_MODIFIERS = {
	MushroomData.Affiliation.FUNGUS: {
		"hp": 1.1,
		"defense": 1.0,
		"attack": 1.0
	},
	MushroomData.Affiliation.MOLD: {
		"hp": 0.9,
		"defense": 1.2,
		"attack": 0.9
	},
	MushroomData.Affiliation.YEAST: {
		"hp": 1.0,
		"defense": 0.9,
		"attack": 1.2
	}
}

# Modificadores según tipo
const TYPE_MODIFIERS = {
	MushroomData.Type.POISON: {
		"hp": 0.95,
		"defense": 1.0,
		"attack": 1.15
	},
	MushroomData.Type.SPREAD: {
		"hp": 1.0,
		"defense": 0.9,
		"attack": 1.1
	},
	MushroomData.Type.HALLUCINOGEN: {
		"hp": 1.05,
		"defense": 1.1,
		"attack": 0.95
	}
}

# Rutas de sprites base (rol + afiliación)
const BASE_SPRITE_PATHS = {
	[MushroomData.Role.DPS, MushroomData.Affiliation.FUNGUS]:"res://assets/dps-fungus.png" ,
	[MushroomData.Role.DPS, MushroomData.Affiliation.MOLD]: "res://assets/dps-mold.png",
	[MushroomData.Role.DPS, MushroomData.Affiliation.YEAST]: "res://assets/dps-yeast.png",
	[MushroomData.Role.HEALER, MushroomData.Affiliation.FUNGUS]: "res://assets/healer-fungus.png",
	[MushroomData.Role.HEALER, MushroomData.Affiliation.MOLD]: "res://assets/healer-mold.png",
	[MushroomData.Role.HEALER, MushroomData.Affiliation.YEAST]: "res://assets/healer-yeast.png",
	[MushroomData.Role.TANK, MushroomData.Affiliation.FUNGUS]: "res://assets/tank-fungus.png",
	[MushroomData.Role.TANK, MushroomData.Affiliation.MOLD]: "res://assets/tank-mold.png",
	[MushroomData.Role.TANK, MushroomData.Affiliation.YEAST]:"res://assets/tank-yeast.png" ,
}

# Nombres de las animaciones base (rol + afiliacion)
const BASE_ANIMATION_NAMES = {
	[MushroomData.Role.DPS, MushroomData.Affiliation.FUNGUS]:"dps-fungus-animation" ,
	[MushroomData.Role.DPS, MushroomData.Affiliation.MOLD]: "dps-mold-animation",
	[MushroomData.Role.DPS, MushroomData.Affiliation.YEAST]: "dps-yeast-animation",
	[MushroomData.Role.HEALER, MushroomData.Affiliation.FUNGUS]: "healer-fungus-animation",
	[MushroomData.Role.HEALER, MushroomData.Affiliation.MOLD]: "healer-mold-animation",
	[MushroomData.Role.HEALER, MushroomData.Affiliation.YEAST]: "healer-yeast-animation",
	[MushroomData.Role.TANK, MushroomData.Affiliation.FUNGUS]: "tank-fungus-animation",
	[MushroomData.Role.TANK, MushroomData.Affiliation.MOLD]: "tank-mold-animation",
	[MushroomData.Role.TANK, MushroomData.Affiliation.YEAST]:"tank-yeast-animation" ,
}

# Rutas de sprites de afiliación
const AFFILIATION_SPRITE_PATHS = {
	MushroomData.Affiliation.FUNGUS: "res://assets/fungus.png",
	MushroomData.Affiliation.MOLD: "res://assets/mold.png",
	MushroomData.Affiliation.YEAST: "res://assets/yeast.png",
}

# Rutas de sprites de tipo
const TYPE_SPRITE_PATHS = {
	MushroomData.Type.POISON: "res://assets/Poison.png",
	MushroomData.Type.SPREAD: "res://assets/Propagation_.png",
	MushroomData.Type.HALLUCINOGEN: "res://assets/Hallucinogen.png",
}

# Rutas de sprites de armas según rol
const WEAPON_SPRITE_PATHS = {
	MushroomData.Role.DPS: "res://assets/combat/dps-item.png",
	MushroomData.Role.HEALER: "res://assets/combat/healer-item.png",
	MushroomData.Role.TANK: "res://assets/combat/tank-item.png",
}

# Crear hongo desde configuración del combate
static func create_from_config(config, is_ally: bool = true) -> MushroomData:
	var role = string_to_role(config.role)
	var affiliation = string_to_affiliation(config.affiliation)
	var type = string_to_type(config.type)
	
	var data = create_mushroom_data(role, affiliation, type, config.name)
	data.is_ally = is_ally
	
	if is_ally and config.has("added_stats"):
		data.added_hp = config.added_stats.added_hp
		data.added_attack = config.added_stats.added_atk
		data.added_defense = config.added_stats.added_def
		data.energy = config.added_stats.energy
	
	return data

# Crear hongo base
static func create_mushroom_data(
	role: MushroomData.Role,
	affiliation: MushroomData.Affiliation,
	type: MushroomData.Type,
	custom_name: String = "Mushroom"
) -> MushroomData:
	var data = MushroomData.new()
	
	data.mushroom_name = custom_name
	data.role = role
	data.affiliation = affiliation
	data.type = type
	
	data.base_sprite_path = get_base_sprite_path(role, affiliation)
	data.affiliation_sprite_path = get_affiliation_sprite_path(affiliation)
	data.type_sprite_path = get_type_sprite_path(type)
	data.weapon_sprite_path = get_weapon_sprite_path(role)
	
	calculate_stats(data)
	
	return data

# Calcular stats con modificadores
static func calculate_stats(data: MushroomData) -> void:
	var base_stats = ROLE_STATS[data.role]
	var hp = base_stats["hp"]
	var defense = base_stats["defense"]
	var attack = base_stats["attack"]
	
	var affiliation_mod = AFFILIATION_MODIFIERS[data.affiliation]
	hp *= affiliation_mod["hp"]
	defense *= affiliation_mod["defense"]
	attack *= affiliation_mod["attack"]
	
	var type_mod = TYPE_MODIFIERS[data.type]
	hp *= type_mod["hp"]
	defense *= type_mod["defense"]
	attack *= type_mod["attack"]
	
	data.base_hp = hp
	data.base_defense = defense
	data.base_attack = attack

static func string_to_role(role_str: String) -> MushroomData.Role:
	match role_str.to_lower():
		"dps": return MushroomData.Role.DPS
		"healer": return MushroomData.Role.HEALER
		"tank": return MushroomData.Role.TANK
		_: return MushroomData.Role.DPS

static func string_to_affiliation(affiliation_str: String) -> MushroomData.Affiliation:
	match affiliation_str.to_lower():
		"fungus": return MushroomData.Affiliation.FUNGUS
		"mold": return MushroomData.Affiliation.MOLD
		"yeast": return MushroomData.Affiliation.YEAST
		_: return MushroomData.Affiliation.FUNGUS

static func string_to_type(type_str: String) -> MushroomData.Type:
	match type_str.to_lower():
		"poison": return MushroomData.Type.POISON
		"spread": return MushroomData.Type.SPREAD
		"hallucinogen": return MushroomData.Type.HALLUCINOGEN
		_: return MushroomData.Type.POISON

static func get_base_sprite_path(role: MushroomData.Role, affiliation: MushroomData.Affiliation) -> String:
	return BASE_SPRITE_PATHS.get([role, affiliation], "")

static func get_affiliation_sprite_path(affiliation: MushroomData.Affiliation) -> String:
	return AFFILIATION_SPRITE_PATHS.get(affiliation, "")

static func get_type_sprite_path(type: MushroomData.Type) -> String:
	return TYPE_SPRITE_PATHS.get(type, "")
	
static func get_animation_name(rol: MushroomData.Role, affiliation: MushroomData.Affiliation):
	return BASE_ANIMATION_NAMES.get([rol, affiliation], "")

static func get_weapon_sprite_path(role: MushroomData.Role) -> String:
	return WEAPON_SPRITE_PATHS.get(role, "")

static func get_base_sprite_path_from_strings(role: String, affiliation: String) -> String:
	var role_enum = string_to_role(role)
	var affiliation_enum = string_to_affiliation(affiliation)
	return get_base_sprite_path(role_enum, affiliation_enum)
