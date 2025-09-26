extends Node2D


@onready var animation_mushroom = $InitialMushroom
@onready var animation_diamond = $Diamond

func _ready():
	animation_mushroom.play("animation-mushroom")
	animation_diamond.play("diamond-animation")
