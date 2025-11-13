extends Node2D

@onready var buy_item = $"buy-item"
@onready var description_label = $"object-info"
@onready var warning = $warning

var types = StoreManager.items_types
var item_selected: Dictionary = StoreManager.item_selected

func _ready() -> void:
	setup_sprite()
	setup_description()

func setup_sprite():
	if ResourceLoader.exists(item_selected.sprite_path):
		buy_item.texture = load(item_selected.sprite_path)

func setup_description():
	if item_selected.description:
		description_label.text = item_selected.description
	
func setup_warning(message: String):
	if not warning.visible:
		warning.text = message
		warning.visible = true

func _on_confirm_pressed() -> void:
	if GameData.money < item_selected.price:
		setup_warning("No spores...")
		
	elif  item_selected.type == "mushroom" && MushroomRegistry.unlocked_mushrooms.size() == 27:
		setup_warning("All mushrooms are unloked")
	
	else:
		if item_selected.amount > 0:
			StoreManager.spent_money(item_selected.price)
			
			if item_selected.type == "mushroom":
				StoreManager.decrement_stock_mushroom(item_selected.index)
				get_tree().change_scene_to_file("res://scenes/obtain_mushroom_scene.tscn")
				
			elif item_selected.type in types:
				GameData.increment_amount(item_selected.type)
				StoreManager.decrement_stock_object(item_selected.type)
				SaveManager.save_game()
				get_tree().change_scene_to_file("res://scenes/store.tscn")
			
		else:
			setup_warning("There is no amount")
		
		SaveManager.save_game()
		
func _on_cancel_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/store.tscn")
