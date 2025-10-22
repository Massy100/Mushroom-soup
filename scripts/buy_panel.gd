extends Node2D

@onready var buy_item = $"buy-item"

var item_selected: Dictionary = StoreManager.item_selected

func _ready() -> void:
	setup_sprite()
	
func setup_sprite():
	buy_item.texture = load(item_selected.item_texture)

func _on_confirm_pressed() -> void:
	print(randi_range(0, 26))
	
func _on_cancel_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/store.tscn")
