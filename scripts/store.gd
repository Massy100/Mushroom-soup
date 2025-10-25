extends Control

@onready var mushroom_container = $"container-mushrooms"
@onready var objects_container = $"container-objects"
@onready var current_money_label: Label = $money

var current_money: int = GameData.money

func _ready() -> void:
	print(current_money)
	setup_money()
	setup_containers()

func setup_money():
	current_money_label.text = "Money: " + str(current_money)

func setup_containers():
	mushroom_container = StoreManager.populate_container(mushroom_container, 4, "mushrooms")
	objects_container = StoreManager.populate_container(objects_container, 4, "objects")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
