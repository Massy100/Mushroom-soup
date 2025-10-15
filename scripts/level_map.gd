extends Control
class_name LevelMap

@onready var scroll_container = $VScrollBar  # Asignamos variable a la scrollbar

# Configuración simple
var max_unlocked_level: int = 1
var level_buttons: Array[LevelButton] = []
var gallery_scene: Node

func _ready():
	collect_all_level_buttons()
	update_levels()

func collect_all_level_buttons():
	"""Encuentra todos los LevelButton en la escena"""
	level_buttons.clear()
	find_level_buttons_recursive(self)
	
	# Ordenar por número de nivel
	level_buttons.sort_custom(func(a, b): return a.level_number < b.level_number)
	
	# Conectar señales
	for button in level_buttons:
		button.level_selected.connect(_on_level_selected)
	
	print("Botones de nivel encontrados: ", level_buttons.size())

func find_level_buttons_recursive(node: Node):
	"""Busca LevelButton en todos los nodos hijos"""
	if node is LevelButton:
		level_buttons.append(node)
	
	for child in node.get_children():
		find_level_buttons_recursive(child)

func update_levels():
	"""Actualizar qué niveles están desbloqueados"""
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
			gallery_scene = load("res://scenes/gallery-mushroom.tscn").instantiate()
			gallery_scene.max_amount_mushrooms = 4
			get_tree().root.add_child(gallery_scene)

			# Opcional: eliminar la escena actual si es necesario
			#get_tree().current_scene.queue_free()
		else:
			print("Error: Configuración del nivel ", level_number, " no encontrada")
	else:
		print("Nivel bloqueado")

func unlock_next_level():
	"""Llamar cuando el jugador complete un nivel"""
	max_unlocked_level += 1
	GameData.selected_level += 1
	update_levels()
	save_progress()

func save_progress():
	"""Guardar progreso del jugador"""
	var save_data = {"max_unlocked_level": max_unlocked_level}
	var file = FileAccess.open("user://progress.save", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()

func load_progress():
	"""Cargar progreso guardado"""
	if FileAccess.file_exists("user://progress.save"):
		var file = FileAccess.open("user://progress.save", FileAccess.READ)
		if file:
			var json_string = file.get_as_text()
			file.close()
			
			var json = JSON.new()
			if json.parse(json_string) == OK:
				var data = json.data
				max_unlocked_level = data.get("max_unlocked_level", 1)

func _input(event):
	# Este script es para pruebas
	if event.is_action_pressed("ui_accept"):  # Enter
		unlock_next_level()
		print("Nivel desbloqueado: ", max_unlocked_level)
	
	if event.is_action_pressed("ui_cancel"):  # Escape  
		max_unlocked_level = 1
		update_levels()
		print("Progreso reiniciado")


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
