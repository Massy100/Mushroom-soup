extends AnimatedSprite2D
 
@onready var animation_care_mushroom = $"."

func _ready():
	animation_care_mushroom.play("mushroom-jump")
