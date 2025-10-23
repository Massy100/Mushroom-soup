extends Node2D

@onready var buy_item = $"buy-item"
@onready var warning = $warning

var types = StoreManager.items_types
var item_selected: Dictionary = StoreManager.item_selected

func _ready() -> void:
	setup_sprite()
	
func setup_sprite():
	buy_item.texture = load(item_selected.item_texture)

func _on_confirm_pressed() -> void:
	if GameData.money < item_selected.price:
		if warning.visible:
			pass
		else:
			warning.visible = not warning.visible
	else:
		StoreManager.spent_money(item_selected.price)
		StoreManager.decrement_stock(item_selected.type)
		if item_selected.type == "mushroom":
			get_tree().change_scene_to_file("res://scenes/obtain_mushroom_scene.tscn")
		elif item_selected.type in types:
			GameData.increment_amount(item_selected.type)
			get_tree().change_scene_to_file("res://scenes/store.tscn")
	
func _on_cancel_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/store.tscn")
