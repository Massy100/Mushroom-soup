extends Resource
class_name EnemyConfig

@export var name: String = "Enemy Mushroom"
@export var affiliation: String
@export var role: String
@export var type: String
@export var max_hp: int = 100
@export var sprite_texture: Texture2D
@export var position: Vector2 = Vector2.ZERO
@export var level: int = 1
@export var ai_behavior: String = "aggressive"
@export var special_abilities: Array = []
@export var drop_items: Array = []
@export var ai_strategy: String = "random"

func _init(p_name: String = "", p_affiliation: String = "", p_hp: int = 100, p_ai_strategy: String = "random", p_position: Vector2 = Vector2.ZERO):
	name = p_name
	affiliation = p_affiliation
	max_hp = p_hp
	position = p_position
	ai_strategy = p_ai_strategy
