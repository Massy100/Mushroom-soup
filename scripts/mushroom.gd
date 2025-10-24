extends Control

@onready var animation_mushroom_care: AnimatedSprite2D = $mushroom
@onready var affiliation_mushroom: Sprite2D = $affiliation

var mushroom_selected: Dictionary = GameData.mushrooms_selected[0]

func _ready():
	var sprite_path = MushroomFactory.get_affiliation_sprite_path(
		MushroomFactory.string_to_affiliation(mushroom_selected.affiliation)
	)
	
	if not sprite_path.is_empty() and ResourceLoader.exists(sprite_path):
		affiliation_mushroom.texture = load(sprite_path)
	
	set_animation(mushroom_selected.role)

func set_animation(role: String):
	if role == "dps":
		animation_mushroom_care.play("dps-jump")
	elif role == "healer":
		animation_mushroom_care.play("healer-jump")
	elif role == "tank":
		animation_mushroom_care.play("tank-jump")
	else:
		animation_mushroom_care.play("mushroom-jump")
		
