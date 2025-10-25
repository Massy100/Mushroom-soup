extends Resource
class_name LevelData

@export var level_number: int
@export var level_name: String
@export var background_texture: Texture2D
@export var background_music: AudioStream
@export var enemy_configurations: Array = []
@export var ally_configurations: Array = []
@export var experience_reward: int = 100
@export var coins_reward: int = 50
@export var time_limit: float = 0.0
@export var special_rules: String = ""
@export var unlock_new_mushroom: bool = false

func _init(p_level_number: int = 1, p_level_name: String = "", p_enemy_configs: Array = []):
	level_number = p_level_number
	level_name = p_level_name
	enemy_configurations = p_enemy_configs
