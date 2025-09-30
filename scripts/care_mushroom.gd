extends Node2D

var cursor_style: Texture

func _ready():
	#Define el cursor para la scena
	cursor_style = load("res://assets/Hand.png")
	if cursor_style:
		set_custom_cursor()

func set_custom_cursor():
	Input.set_custom_mouse_cursor(cursor_style)
