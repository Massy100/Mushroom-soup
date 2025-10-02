extends Control

@onready var background = $background
@onready var choose_button = $choose
@onready var back_button = $Back

var mushroom_scene = preload("res://scenes/mushroom-select.tscn")
var grid_container: GridContainer
var total_slots = 27

func _ready():
	create_grid()
	await get_tree().process_frame
	populate_mushrooms()

func create_grid():
	grid_container = GridContainer.new()
	grid_container.columns = 3
	grid_container.add_theme_constant_override("h_separation", 20)
	grid_container.add_theme_constant_override("v_separation", 15)
	
	# Posicionamiento centrado para 720x1280
	grid_container.position = Vector2(110, 180)
	grid_container.size = Vector2(500, 900)
	
	add_child(grid_container)

func populate_mushrooms():
	if not grid_container:
		return
	
	# Limpiar hijos existentes
	var children = grid_container.get_children()
	for child in children:
		grid_container.remove_child(child)
		child.queue_free()
	
	# Crear 27 slots
	for i in range(total_slots):
		var slot = create_mushroom_slot(i)
		grid_container.add_child(slot)

func create_mushroom_slot(index: int) -> Control:
	var slot_container = Control.new()
	slot_container.custom_minimum_size = Vector2(160, 90)
	
	# Crear el círculo amarillo
	var circle_panel = Panel.new()
	circle_panel.size = Vector2(85, 85)
	circle_panel.position = Vector2(37.5, 2.5)  # Centrar el círculo en el slot
	
	var stylebox = StyleBoxFlat.new()
	stylebox.bg_color = Color(0.15, 0.15, 0.15, 0.9)
	stylebox.border_color = Color(1.0, 0.85, 0.0)
	stylebox.border_width_left = 4
	stylebox.border_width_right = 4
	stylebox.border_width_top = 4
	stylebox.border_width_bottom = 4
	stylebox.corner_radius_top_left = 42
	stylebox.corner_radius_top_right = 42
	stylebox.corner_radius_bottom_left = 42
	stylebox.corner_radius_bottom_right = 42
	
	circle_panel.add_theme_stylebox_override("panel", stylebox)
	slot_container.add_child(circle_panel)
	
	# Obtener datos del hongo
	var mushroom_data = get_mushroom_data(index)
	
	# Instanciar el hongo
	var mushroom = mushroom_scene.instantiate()
	
	# CRÍTICO: Centrar el hongo en el círculo
	# El círculo está en (37.5, 2.5) y mide 85x85
	# El centro del círculo es: (37.5 + 85/2, 2.5 + 85/2) = (80, 45)
	mushroom.position = Vector2(80, 45)
	mushroom.scale = Vector2(0.7, 0.7)
	
	# Configurar el hongo
	if mushroom.has_method("set_index"):
		mushroom.set_index(index)
	
	if mushroom.has_method("set_mushroom_type"):
		mushroom.set_mushroom_type(mushroom_data.type)
	
	if mushroom.has_method("set_locked"):
		mushroom.set_locked(!mushroom_data.unlocked)
	
	# Conectar señal
	if mushroom.has_signal("mushroom_selected"):
		mushroom.mushroom_selected.connect(_on_mushroom_selected)
	
	slot_container.add_child(mushroom)
	
	return slot_container

func get_mushroom_data(index: int) -> Dictionary:
	# AQUÍ defines qué hongos están desbloqueados
	var unlocked = [0, 1, 2, 3]  # Solo los primeros 4 desbloqueados
	
	var types = [
		"red", "blue", "green", "yellow",
		"purple", "orange", "pink", "cyan",
		"brown", "white", "black", "rainbow",
		"red", "blue", "green", "yellow",
		"purple", "orange", "pink", "cyan",
		"brown", "white", "black", "rainbow",
		"red", "blue", "green"
	]
	
	return {
		"unlocked": index in unlocked,
		"type": types[index] if index < types.size() else "default",
		"index": index
	}
	
func _on_mushroom_selected(index: int, type: String):
	print("¡Hongo seleccionado! Índice: ", index, " Tipo: ", type)

func _on_back_pressed():
	get_tree().quit()
	
