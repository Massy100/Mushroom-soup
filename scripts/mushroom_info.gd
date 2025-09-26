extends Control

@onready var change_name_scene = $"change-name"
@onready var name_node = $mushroom/name
@onready var edit_node = $mushroom/edit
@onready var cancel_button = change_name_scene.get_node("ColorRect/cancel")
@onready var confirm_button = change_name_scene.get_node("ColorRect/confirm")
@onready var line_edit_node = change_name_scene.get_node("ColorRect/edit-name")

func _ready():
	if cancel_button:
		_on_cancel_pressed()
	if confirm_button:
		_on_confirm_pressed()

func _on_edit_pressed():
	change_visible()
	
func _on_cancel_pressed():
	cancel_button.connect("pressed", Callable(self, "change_visible"))

func _on_confirm_pressed():
	confirm_button.connect("pressed", Callable(self, "change_name"))

func change_visible():
	change_name_scene.visible = not change_name_scene.visible
	name_node.visible = not name_node.visible
	edit_node.visible = not edit_node.visible
	
func change_name():
	if line_edit_node:
		name_node.text = line_edit_node.text
	change_visible()
