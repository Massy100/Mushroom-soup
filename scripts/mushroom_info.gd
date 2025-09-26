extends Control

@onready var change_name = $"change-name"

func _on_button_pressed() -> void:
	change_name.visible = not change_name.visible
	
