extends Node

var selected_level: int = 1
var player_ally_configs: Array = []

func setup_player_allies() -> Array:
	var allies = [
		create_ally_config("Mi Fungi", Mushroom.Affiliation.SETA, 120, Mushroom.Role.DPS, Mushroom.Type.VENENO),
		create_ally_config("Mi Shroom", Mushroom.Affiliation.MOHO, 110, Mushroom.Role.TANQUE, Mushroom.Type.PROPAGACION),
		create_ally_config("Mi Tercer Shroom", Mushroom.Affiliation.MOHO, 110, Mushroom.Role.TANQUE, Mushroom.Type.PROPAGACION),
		
	]
	return allies

func create_ally_config(name: String, affiliation: Mushroom.Affiliation, hp: int, role: Mushroom.Role, type: Mushroom.Type) -> AllyConfig:
	var config = AllyConfig.new(name, affiliation, hp)
	config.role = role
	config.type = type
	return config
