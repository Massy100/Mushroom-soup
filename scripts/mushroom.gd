extends Control
 
@onready var animation_care_mushroom = $"mushroom"

func _ready():
	animation_care_mushroom.play("mushroom-jump")
