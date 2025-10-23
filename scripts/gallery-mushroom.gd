extends Control

@onready var background = $background
@onready var choose_button = $choose

var mushroom: Node
var loading_scene: LoadingScreen

var grid_container: GridContainer

var total_slots: int = 27
var max_amount_mushrooms: int = 1
var last_scene_name: String = GameData.last_scene_name

var mushroom_slots: Array = []
var mushroom_slots_select: Array = []
var mushrooms_order: Array = MushroomData.create_order()
var mushrooms_unlocked: Array = GameData.mushrooms_unlock

var color_normal = Color(1.0, 0.85, 0.0)
var color_selected = Color(0.0, 0.0, 1.0)
var role_sprites: Dictionary = MushroomData.mushroom_role_sprites
var affiliation_sprites: Dictionary = MushroomData.mushroom_affiliation_sprites

func _ready():
	# Crea el contenedor de los hongos
	create_grid()
	# Espera a que se carge el grid
	await get_tree().process_frame
	# Se agregan los hongos al gird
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
	
	mushroom = load("res://scenes/mushroom-select.tscn").instantiate()
	mushroom.name = "Mushroom"
	mushroom.position = Vector2(80, 45)
	mushroom.scale = Vector2(0.7, 0.7)
	
	apply_mushroom_sprite(mushroom, mushroom_data.rol, mushroom_data.unlocked)
	slot_container.add_child(mushroom)
	
	# añade el icono de la afiliacion
	if mushroom_data.unlocked:
		var class_icon = create_class_icon(mushroom_data.affiliation)
		class_icon.position = Vector2(105, 40)
		slot_container.add_child(class_icon)
	
	var click_button = Button.new()
	click_button.size = Vector2(85, 85)
	click_button.position = Vector2(37.5, 2.5)
	click_button.flat = true
	click_button.modulate = Color(1, 1, 1, 0)
	
	click_button.set_meta("mushroom_index", mushroom_data.index)
	click_button.set_meta("mushroom_type", mushroom_data.rol)
	click_button.set_meta("mushroom_unlocked", mushroom_data.unlocked)
	
	click_button.pressed.connect(_on_mushroom_clicked.bind(mushroom_data.index, mushroom_data.rol,
	mushroom_data.affiliation , mushroom_data.type, mushroom_data.name, mushroom_data.stats, 
	mushroom_data.added_stats, mushroom_data.unlocked))
	slot_container.add_child(click_button)
	
	return slot_container

func apply_mushroom_sprite(mushroom: Control, rol: String, unlocked: bool):
	var sprite = find_sprite_in_node(mushroom)
	
	if sprite and sprite is Sprite2D:
		var sprite_path = ""
		if unlocked:
			if role_sprites.has(rol):
				sprite_path = role_sprites[rol]
				
		else:
			sprite_path = role_sprites["locked"]
		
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
	icon.size = Vector2(60, 60)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	if affiliation_sprites.has(affiliation):
		var sprite_path = affiliation_sprites[affiliation]
		if ResourceLoader.exists(sprite_path):
			var texture = load(sprite_path)
			icon.texture = texture
			
	return icon

func get_mushroom_data(index: int) -> Dictionary:
	var mushroom_info: Array = mushrooms_order[index]
	
	return {
		#El mushroom debe de tener las mismas caracteristicas que el guardado
		"index": index,
		"unlocked": index in mushrooms_unlocked,
		"rol": mushroom_info[0],
		"affiliation": mushroom_info[1],
		"type": mushroom_info[2],
		"name": mushroom_info[3],
		"stats": mushroom_info[4],
		"added_stats": mushroom_info[5]
	}

func _on_mushroom_clicked(index: int, rol: String, affiliation: String, type: String, name: String, stats: Dictionary, added, unlocked: bool):
	if unlocked:
		var mushroom_data = {
			"index": index,
			"name": name,
			"role": rol,
			"affiliation": affiliation,
			"type": type,
			"stats": stats,
			"added_stats": added
		}
		is_select(mushroom_data)
		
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
	var last_scene: Node
	if last_scene_name == "main_menu":
		last_scene = load("res://scenes/main_menu.tscn").instantiate()
		get_tree().root.add_child(last_scene)
	elif last_scene_name == "level_map":
		last_scene = load("res://scenes/level_map.tscn").instantiate()
		get_tree().root.add_child(last_scene)
	
func _on_continue_pressed():
	MushroomData.mushrooms_selected = mushroom_slots_select
	if last_scene_name == "level_map" && mushroom_slots_select.size() <= 4 && mushroom_slots_select.size() >= 1:
		_go_to_combat_scene()

	elif last_scene_name == "main_menu" && mushroom_slots_select.size() == 1:
		_go_to_care_scene()
		
	else :
		print("No hay suficientes hongos")

func _go_to_combat_scene():
	loading_scene = load("res://scenes/loading_screen.tscn").instantiate()
	loading_scene.next_scene_path = "res://scenes/combat.tscn"
	get_tree().root.add_child(loading_scene)

func  _go_to_care_scene():
	get_tree().change_scene_to_file("res://scenes/care-mushroom.tscn")
