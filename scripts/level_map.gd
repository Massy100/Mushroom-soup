extends Control
class_name LevelMap

@onready var scroll_container = $VScrollBar

var max_unlocked_level: int = 1
var level_buttons: Array[LevelButton] = []
var gallery_scene: Node

func _ready():
	max_unlocked_level = GameData.max_level
	collect_all_level_buttons()
	update_levels()

func collect_all_level_buttons():
	level_buttons.clear()
	find_level_buttons_recursive(self)
	level_buttons.sort_custom(func(a, b): return a.level_number < b.level_number)
	
	for button in level_buttons:
		button.level_selected.connect(_on_level_selected)
	
	print("Botones de nivel encontrados: ", level_buttons.size())

func find_level_buttons_recursive(node: Node):
	if node is LevelButton:
		level_buttons.append(node)
	
	for child in node.get_children():
		find_level_buttons_recursive(child)

func update_levels():
	for button in level_buttons:
		button.set_unlocked(button.level_number <= max_unlocked_level)
		if button.level_number < max_unlocked_level:
			button.set_check()

func _on_level_selected(level_number: int):
	print("Nivel seleccionado: ", level_number)
	
	if level_number <= max_unlocked_level:
		print("¡Cargando nivel ", level_number, "!")
		
		if LevelManager.level_exists(level_number):
			GameData.selected_level = level_number
			GameData.last_scene_name = "level_map"
			GameData.max_amount_mushrooms = 4
			get_tree().change_scene_to_file("res://scenes/gallery-mushroom.tscn")
		else:
			print("Error: Configuración del nivel ", level_number, " no encontrada")
	else:
		print("Nivel bloqueado")

func unlock_next_level():
	max_unlocked_level += 1
	GameData.selected_level = max_unlocked_level
	GameData.max_level = max_unlocked_level
	update_levels()
	SaveManager.save_game()

func _input(event):
	# Este script es para pruebas
	if event.is_action_pressed("ui_accept"):  # Enter
		unlock_next_level()
		print("Nivel desbloqueado: ", max_unlocked_level)
	
	if event.is_action_pressed("ui_cancel"):  # Escape  
		GameData.max_level = 1
		max_unlocked_level = 1
		update_levels()
		SaveManager.save_game()
		
		print("Progreso reiniciado")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")




func _on_help_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/help_menu.tscn")
