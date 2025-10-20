extends Node2D

@onready var sprite1 = $AnimationStarA
@onready var sprite2 = $AnimationStarA2
@onready var sprite3 = $AnimationStarA3
@onready var sprite4 = $AnimationStarB
@onready var sprite5 = $AnimationStarB2
@onready var sprite6 = $AnimationStarB3

func _ready():
	sprite1.play()
	sprite2.play()
	sprite3.play()
	sprite4.play()
	sprite5.play()
	sprite6.play()


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_map.tscn")
