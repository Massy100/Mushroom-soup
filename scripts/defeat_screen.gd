extends Node2D

@onready var cauldron_animation = $AnimatedSprite2D

func _ready():
	cauldron_animation.play("cauldron-animation")
