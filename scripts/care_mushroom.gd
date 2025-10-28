extends Node2D

var cursor_style: Texture

@onready var change_name_scene = $"change-name"
@onready var cancel_button = change_name_scene.get_node("cancel")
@onready var confirm_button = change_name_scene.get_node("confirm")
@onready var line_edit_node = change_name_scene.get_node("edit-name")

@onready var mushroom_info_scene = $"mushroom-info"
@onready var name_node = mushroom_info_scene.get_node("mushroom/name")
@onready var edit_button = mushroom_info_scene.get_node("mushroom/edit")

@onready var rack_objects_scene = $"rack-objects"

var mushroom_select = GameData.mushrooms_selected[0]

func _ready():
	cursor_style = load("res://assets/Hand.png")
	if cursor_style:
		set_custom_cursor()
	
	name_node.text = mushroom_select.name
	
	if edit_button:
		_on_edit_pressed()
	if cancel_button:
		_on_cancel_pressed()
	if confirm_button:
		_on_confirm_pressed()

func set_custom_cursor():
	Input.set_custom_mouse_cursor(cursor_style)

func _on_edit_pressed():
	edit_button.connect("pressed", Callable(self, "change_visible"))

func _on_cancel_pressed():
	cancel_button.connect("pressed", Callable(self, "change_visible"))

func _on_confirm_pressed():
	confirm_button.connect("pressed", Callable(self, "change_name"))

func change_visible():
	change_name_scene.visible = not change_name_scene.visible
	name_node.visible = not name_node.visible
	edit_button.visible = not edit_button.visible
	rack_objects_scene.visible = not rack_objects_scene.visible

func change_name():
	if line_edit_node:
		name_node.text = line_edit_node.text
		MushroomRegistry.set_custom_name(mushroom_select.index, line_edit_node.text)
		SaveManager.save_game()
	
	change_visible()

func _on_back_pressed() -> void:
	print(MushroomRegistry.care_stats)
	ControlStats.add_stats(str(mushroom_select.index))
	print(MushroomRegistry.care_stats)
	SaveManager.save_game()
	Input.set_custom_mouse_cursor(null)
	get_tree().change_scene_to_file("res://scenes/gallery-mushroom.tscn")
