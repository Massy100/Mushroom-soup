extends Control
 
@onready var animation_mushroom_care: AnimatedSprite2D = $mushroom
@onready var affiliation_mushroom: Sprite2D = $affiliation

var mushroom_selected: Dictionary = MushroomData.mushrooms_selected[0]
var affiliatons_sprites: Dictionary = MushroomData.mushroom_affiliation_sprites

func _ready():
	print(affiliatons_sprites[mushroom_selected.affiliation])
	affiliation_mushroom.texture = load(set_affiliation(mushroom_selected.affiliation))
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
	

func set_affiliation(affiliation: String):
	return affiliatons_sprites[affiliation]
		
