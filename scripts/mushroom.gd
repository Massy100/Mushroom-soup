extends Control

@onready var animation_mushroom_care: AnimatedSprite2D = $mushroom
@onready var affiliation_mushroom: Sprite2D = $affiliation
@onready var type_mushroom: Sprite2D = $type

var mushroom_selected: Dictionary = GameData.mushrooms_selected[0]

func _ready():
	setup_type(mushroom_selected.type)
	setup_affiliation(mushroom_selected.affiliation)
	setup_animation(mushroom_selected.role, mushroom_selected.affiliation)


func setup_type(type: String):
	var sprite_path = MushroomFactory.get_type_sprite_path(
		MushroomFactory.string_to_type(type)
	)
	if not sprite_path.is_empty() and ResourceLoader.exists(sprite_path):
		type_mushroom.texture = load(sprite_path)

func setup_affiliation(affiliation):
	var sprite_path = MushroomFactory.get_affiliation_sprite_path(
		MushroomFactory.string_to_affiliation(mushroom_selected.affiliation)
	)
	
	if not sprite_path.is_empty() and ResourceLoader.exists(sprite_path):
		affiliation_mushroom.texture = load(sprite_path)

func setup_animation(role: String, affiliation: String):
	var animation_name = MushroomFactory.get_animation_name(
		MushroomFactory.string_to_role(role),
		MushroomFactory.string_to_affiliation(affiliation)
	)
	
	animation_mushroom_care.play(animation_name)
		
