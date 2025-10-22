extends Node

var mushrooms_items: int = MushroomData.total_mushrooms
var items_types: Array = ["mushroom", "bag", "headphone", "pot", "sponge"]
var item_selected: Dictionary
var items_stock: Dictionary = {
	"mushroom": 6,
	"bag": 10,
	"headphone": 10, 
	"pot": 10,
	"sponge": 10 
}
var items_sprites: Dictionary = {
	"mushroom": "res://assets/Buy_mushroom.png",
	"bag": "res://assets/mini_Medicine.png",
	"headphone": "res://assets/mini_Headsets.png", 
	"pot": "res://assets/mini_Pot.png",
	"sponge": "res://assets/mini_Sponge.png" 
}
var items_price: Dictionary = {
	"mushroom": 100,
	"bag": 200,
	"headphone": 150, 
	"pot": 100,
	"sponge": 250 
}

var item_scene = preload("res://scenes/store_item.tscn")

func populate_container(container: HBoxContainer, slots: int, type_container: String) -> HBoxContainer:
	if container.get_child_count() > 0:
		return container
		
	for i in range(slots):
		var type = get_type(i, type_container) 
		var item = create_item(i, type)
		container.add_child(item)
			
	return container

func get_type(index: int, type_container) -> String:
	if type_container == "objects":
		return items_types[index + 1]
		
	return items_types[0]

func create_item(index: int, type: String) -> Control:
	var new_item = item_scene.instantiate() as StoreItem 
	var item_data = create_data(index, type)
	new_item.data = item_data
	return new_item

func create_data(index: int, type: String) -> Dictionary:
	return {
		"index": index,
		"type": type,
		"sprite_path": items_sprites[type],
		"amount": items_stock[type],
		"price": items_price[type]
	}

func decrement_stock(type: String):
	items_stock[type] -= 1

func update_stock(type: String, amount: int):
	items_stock[type] += amount

func get_mushroom() -> Array:
	var mushrooms_list = MushroomData.create_combinations()
	var mushroom_index = randi_range(0, mushrooms_items)
	var unlock_new_mushroom = MushroomData.get_mushroom_data(mushroom_index, mushrooms_list)
	if unlock_new_mushroom.unlocked == true:
		get_mushroom()
		
	return mushrooms_list
	
