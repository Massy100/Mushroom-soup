extends Control
class_name StoreItem

@export var data: Dictionary

@onready var item_sprite: Sprite2D = $item
@onready var price_label: Label = $item/price
@onready var amount_label: Label = $item/amount

func _ready() -> void:
	setup_price()
	setup_amount()
	setup_sprite()
	
func setup_price():
	price_label.text = str(data.price)

func setup_amount():
	amount_label.text = str(data.amount)
	
func setup_sprite():
	item_sprite.texture = load(data.sprite_path)
	
func _on_itemarea_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if Input.is_action_just_pressed("left_click"):
		StoreManager.item_selected = create_item_data()
		get_tree().change_scene_to_file("res://scenes/buy_panel.tscn")
		
	if Input.is_action_just_released("left_click"):
		pass
		
func create_item_data() -> Dictionary:
	return {
		"index": data.index,
		"item_texture": data.sprite_path,
		"type": data.type,
		"price": data.price
	}
	
