extends Node

var stocks_mushrooms: Array
var items_types: Array = ["mushroom", "bags", "headphones", "pots", "sponges"]
var item_selected: Dictionary

var items_stock: Dictionary = {
	"bags": 10,
	"headphones": 10,
	"pots": 10,
	"sponges": 10
}

var items_sprites: Dictionary = {
	"mushroom": "res://assets/Buy_mushroom.png",
	"bags": "res://assets/mini_Medicine.png",
	"headphones": "res://assets/mini_Headsets.png",
	"pots": "res://assets/mini_Pot.png",
	"sponges": "res://assets/mini_Sponge.png"
}

var items_price: Dictionary = {
	"mushroom": 500,
	"bags": 125,
	"headphones": 150,
	"pots": 100,
	"sponges": 250
}

var item_description: Dictionary = {
	"mushroom": "This object unlock a new mushroom", 
	"bags": "This object increases the health of the mushrooms",
	"headphones": "This object increases the happiness of the mushrooms", 
	"pots": "This object increases the rest of the mushrooms",
	"sponges": "This object increases the cleanning of the mushrooms",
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

func get_type(index: int, type_container: String) -> String:
	if type_container == "objects":
		return items_types[index + 1]
	
	return items_types[0]

func create_item(index: int, type: String) -> Control:
	var new_item = item_scene.instantiate() as StoreItem
	var item_data = create_data(index, type)
	new_item.data = item_data
	return new_item

func create_data(index: int, type: String) -> Dictionary:
	var amount: int = 0
	if type == "mushroom":
		amount = stocks_mushrooms[index]
	else:
		amount = items_stock[type]
	
	return {
		"index": index,
		"type": type,
		"sprite_path": items_sprites[type],
		"amount": amount,
		"description": item_description[type],
		"price": items_price[type],
	}

func decrement_stock_mushroom(index: int):
	if index < 4:
		stocks_mushrooms[index] -= 1

func decrement_stock_object(type: String):
	if items_stock.has(type):
		items_stock[type] -= 1

func update_stock(type: String, amount: int):
	if items_stock.has(type):
		items_stock[type] += amount

func spent_money(price: int):
	GameData.money -= price
