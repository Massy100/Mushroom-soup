extends Resource
class_name AllyConfig

@export var name: String = "Ally Mushroom"
@export var affiliation: Mushroom.Affiliation = Mushroom.Affiliation.SETA
@export var role: Mushroom.Role = Mushroom.Role.DPS
@export var type: Mushroom.Type = Mushroom.Type.VENENO
@export var max_hp: int = 100
@export var sprite_texture: Texture2D
@export var position: Vector2 = Vector2.ZERO
@export var level: int = 1
@export var attack_power: int = 30
@export var defense: int = 10
@export var speed: int = 15
@export var equipped_items: Array = []
@export var learned_abilities: Array = []

func _init(p_name: String = "", p_affiliation: Mushroom.Affiliation = Mushroom.Affiliation.SETA, p_hp: int = 100, p_position: Vector2 = Vector2.ZERO):
	name = p_name
	affiliation = p_affiliation
	max_hp = p_hp
	position = p_position
