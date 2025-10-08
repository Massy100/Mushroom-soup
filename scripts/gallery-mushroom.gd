extends Control

@onready var background = $background
@onready var choose_button = $choose

var mushroom_scene = preload("res://scenes/mushroom-select.tscn")
var grid_container: GridContainer
var total_slots: int = 27
var mushrooms_unlocked: Array = [0, 1, 10, 19, 12]
var max_amount_mushrooms: int = 4

var rols:  Array = ["dps", "healer", "tank"]
var affiliations: Array = ["fungus", "mold", "yeast"]
var types: Array = ["poison", "spread", "Hallucinogen"]

var mushroom_attributes: Array
var mushroom_slots: Array = []
var mushroom_slots_select: Array = []
var mushrooms_order: Array = []

var color_normal = Color(1.0, 0.85, 0.0)
var color_selected = Color(0.0, 0.0, 1.0)

var mushroom_role_sprites = {
	"dps": "res://assets/yeast-mushroom.png",
	"healer": "res://assets/fungus-mushroom.png",
	"tank": "res://assets/tank-mushroom.png",
	"locked": "res://assets/Blocked.png"
}

var mushroom_affiliation_sprites = {
	"fungus": "res://assets/fungus.png",
	"mold": "res://assets/mold.png",
	"yeast": "res://assets/yeast.png"
}

func _ready():
	# Crea el contenedor de los hongos
	create_grid()
	# Crea el orden en el que se van a mostrar los hongos
	create_order()
	# Espera a que se carge el grid
	await get_tree().process_frame
	# Toda la logica de los hongos
	populate_mushrooms()

func create_grid():
	grid_container = GridContainer.new()
	grid_container.columns = 3
	grid_container.add_theme_constant_override("h_separation", 20)
	grid_container.add_theme_constant_override("v_separation", 15)
	grid_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grid_container.position = Vector2(110, 180)
	grid_container.size = Vector2(500, 900)
	add_child(grid_container)

func create_order():
	for rol in rols:
		for affiliation in affiliations:
			for type in types:
				mushroom_attributes = [rol, affiliation, type]
				mushrooms_order.append(mushroom_attributes)

func populate_mushrooms():
	if not grid_container:
		return
	
	mushroom_slots.clear()
	var children = grid_container.get_children()
	for child in children:
		grid_container.remove_child(child)
		child.queue_free()
	
	for i in range(total_slots):
		var slot = create_mushroom_slot(i)
		grid_container.add_child(slot)
		mushroom_slots.append(slot)

func create_mushroom_slot(index: int) -> Control:
	var slot_container = Control.new()
	slot_container.custom_minimum_size = Vector2(160, 90)
	slot_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var mushroom_data = get_mushroom_data(index)
	
	var circle_panel = Panel.new()
	circle_panel.name = "CirclePanel"
	circle_panel.size = Vector2(85, 85)
	circle_panel.position = Vector2(37.5, 2.5)
	
	var stylebox = StyleBoxFlat.new()
	stylebox.bg_color = Color(0.15, 0.15, 0.15, 0.9)
	stylebox.border_color = color_normal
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
	
	var mushroom = mushroom_scene.instantiate()
	mushroom.name = "Mushroom"
	mushroom.position = Vector2(80, 45)
	mushroom.scale = Vector2(0.7, 0.7)
	
	apply_mushroom_sprite(mushroom, mushroom_data.rol, mushroom_data.unlocked)
	slot_container.add_child(mushroom)
	
	# añade el icono de la afiliacion
	if mushroom_data.unlocked:
		var class_icon = create_class_icon(mushroom_data.affiliation)
		class_icon.position = Vector2(80, 72)
		slot_container.add_child(class_icon)
	
	var click_button = Button.new()
	click_button.size = Vector2(85, 85)
	click_button.position = Vector2(37.5, 2.5)
	click_button.flat = true
	click_button.modulate = Color(1, 1, 1, 0)
	
	click_button.set_meta("mushroom_index", mushroom_data.index)
	click_button.set_meta("mushroom_type", mushroom_data.rol)
	click_button.set_meta("mushroom_unlocked", mushroom_data.unlocked)
	
	click_button.pressed.connect(_on_mushroom_clicked.bind(mushroom_data.index, mushroom_data.rol, mushroom_data.affiliation , mushroom_data.type, mushroom_data.unlocked))
	slot_container.add_child(click_button)
	
	return slot_container

func apply_mushroom_sprite(mushroom: Control, rol: String, unlocked: bool):
	var sprite = find_sprite_in_node(mushroom)
	
	if sprite and sprite is Sprite2D:
		var sprite_path = ""
		if unlocked:
			if mushroom_role_sprites.has(rol):
				sprite_path = mushroom_role_sprites[rol]
				
		else:
			sprite_path = mushroom_role_sprites["locked"]
		
		if sprite_path != "" and ResourceLoader.exists(sprite_path):
			var texture = load(sprite_path)
			sprite.texture = texture

func find_sprite_in_node(node: Node) -> Sprite2D:
	if node is Sprite2D:
		return node
	
	for child in node.get_children():
		var sprite = find_sprite_in_node(child)
		if sprite:
			return sprite
	
	return null

func create_class_icon(affiliation: String) -> TextureRect:
	var icon = TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.custom_minimum_size = Vector2(30, 30)
	icon.size = Vector2(40, 40)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = Vector2(-15, -15)
	
	if mushroom_affiliation_sprites.has(affiliation):
		var sprite_path = mushroom_affiliation_sprites[affiliation]
		if ResourceLoader.exists(sprite_path):
			var texture = load(sprite_path)
			icon.texture = texture
			
	return icon

func get_mushroom_data(index: int) -> Dictionary:
	mushroom_attributes = mushrooms_order[index]
	
	return {
		#El mushroom debe de trener las mismas caracteristicas que el guardado
		"unlocked": index in mushrooms_unlocked,
		"rol": mushroom_attributes[0],
		"affiliation": mushroom_attributes[1],
		"type": mushroom_attributes[2],
		"index": index
	}

func _on_mushroom_clicked(index: int, rol: String, affiliation: String, type: String, unlocked: bool):
	if unlocked:
		print("¡Hongo seleccionado! Índice: ", index, " Rol: ", rol, " Affiliation: ", affiliation, " Tipo: ", type)
		var mushroom_data = {
			"index": index,
			"rol": rol,
			"affiliation": affiliation,
			"type": type,
		}
		is_select(mushroom_data)
		print(mushroom_slots_select)
		
	else:
		print("Hongo bloqueado - Índice: ", index)

func is_select(data: Dictionary):
	var select = remove_mushroom(data)
	if !select:
		add_mushroom(data)

func add_mushroom(data: Dictionary):
	if mushroom_slots_select.size() < max_amount_mushrooms:
		mushroom_slots_select.append(data)
		set_border_color(data.index, color_selected)

func remove_mushroom(data: Dictionary) -> bool:
	if mushroom_slots_select.size() > 0:
		# i es el index de la lista de mushroom_slots_select
		for i in range(mushroom_slots_select.size()):
			var mushroom = mushroom_slots_select[i]
			if mushroom.index == data.index:
				mushroom_slots_select.remove_at(i)
				reset_border_color(data.index)
				return true
			
	return false

func set_border_color(index: int, color: Color):
	if index < 0 or index >= mushroom_slots.size():
		return
	
	var slot = mushroom_slots[index]
	var circle_panel = slot.get_node_or_null("CirclePanel")
	
	if circle_panel and circle_panel is Panel:
		var stylebox = circle_panel.get_theme_stylebox("panel")
		if stylebox and stylebox is StyleBoxFlat:
			stylebox.border_color = color

func reset_border_color(index: int):
	set_border_color(index, color_normal)

func _on_back_pressed():
	get_tree().quit()
