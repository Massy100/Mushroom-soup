extends Control

@onready var background = $background
@onready var choose_label: Label = $choose

var choose_message = "Choose your mushroom"

var mushroom: Node
var loading_scene: LoadingScreen
var grid_container: GridContainer

var total_slots: int = MushroomRegistry.total_mushrooms
var max_amount_mushrooms: int = 1
var mushroom_numeration: int = 0
var last_scene_name: String = GameData.last_scene_name

var mushroom_slots: Array = []
var mushroom_slots_select: Array = []

var color_normal = Color(1.0, 0.85, 0.0)
var color_selected = Color(0.0, 0.0, 1.0)
var color_unactivate = Color(255, 0.0, 0.0) 

func _ready():
	if last_scene_name == "level_map":
		choose_message = "Choose your mushroom (max 4)"
	else:
		choose_message = "Choose your mushroom"
	
	choose_label.text = choose_message
	create_grid()
	await get_tree().process_frame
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
	
	var combinations = MushroomRegistry.generate_all_combinations()
	
	for i in range(total_slots):
		var slot = create_mushroom_slot(i, combinations[i])
		grid_container.add_child(slot)
		mushroom_slots.append(slot)

func create_mushroom_slot(index: int, mushroom_data: Dictionary) -> Control:
	var slot_container = Control.new()
	slot_container.custom_minimum_size = Vector2(160, 90)
	slot_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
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
	
	apply_mushroom_sprite(mushroom, mushroom_data.role, mushroom_data.affiliation, mushroom_data.unlocked)
	slot_container.add_child(mushroom)
	
	if mushroom_data.unlocked:
		create_icons(slot_container, mushroom_data.affiliation, mushroom_data.type)
		create_name(slot_container, mushroom_data.name)
		
	var click_button = Button.new()
	click_button.size = Vector2(85, 85)
	click_button.position = Vector2(37.5, 2.5)
	click_button.flat = true
	click_button.modulate = Color(1, 1, 1, 0)
	
	click_button.set_meta("mushroom_index", mushroom_data.index)
	click_button.set_meta("mushroom_type", mushroom_data.role)
	click_button.set_meta("mushroom_unlocked", mushroom_data.unlocked)
	
	click_button.pressed.connect(_on_mushroom_clicked.bind(
		mushroom_data.index,
		mushroom_data.role,
		mushroom_data.affiliation,
		mushroom_data.type,
		mushroom_data.name,
		mushroom_data.stats,
		mushroom_data.added_stats,
		mushroom_data.unlocked
	))
	
	slot_container.add_child(click_button)
	
	return slot_container

func apply_mushroom_sprite(mushroom: Control, role: String, affiliation: String,unlocked: bool):
	var sprite = find_sprite_in_node(mushroom)
	
	if sprite and sprite is Sprite2D:
		var sprite_path = ""
		if unlocked:
			sprite_path = MushroomFactory.get_base_sprite_path_from_strings(role, affiliation)
		else:
			sprite_path = "res://assets/Blocked.png"
		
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

func create_icons(slot: Control, affiliation: String, type: String) -> void:
	var affiliation_icon = create_icon_affiliation(affiliation)
	var type_icon = create_icon_type(type)
	
	affiliation_icon.position = Vector2(115, 0)
	type_icon.position = Vector2(80, 40)
	
	slot.add_child(affiliation_icon)
	slot.add_child(type_icon)

func create_icon_affiliation(affiliation: String) -> TextureRect:
	var icon = TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.custom_minimum_size = Vector2(30, 30)
	icon.size = Vector2(40, 40)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	var sprite_path = MushroomFactory.get_affiliation_sprite_path(
		MushroomFactory.string_to_affiliation(affiliation)
	)
	
	if not sprite_path.is_empty() and ResourceLoader.exists(sprite_path):
		var texture = load(sprite_path)
		icon.texture = texture
	
	return icon

func create_icon_type(type: String) -> TextureRect:
	var icon = TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.custom_minimum_size = Vector2(30, 30)
	icon.size = Vector2(65, 55)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	var sprite_path = MushroomFactory.get_type_sprite_path(
		MushroomFactory.string_to_type(type)
	)
	
	if not sprite_path.is_empty() and ResourceLoader.exists(sprite_path):
		var texture = load(sprite_path)
		icon.texture = texture
	
	return icon
	
func create_name(slot: Control, name: String) -> void:
	var name_label = Label.new()
	name_label.text = name.capitalize()

	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.custom_minimum_size = Vector2(100, 40)
	name_label.size_flags_horizontal = Control.SIZE_FILL
	name_label.size_flags_vertical = Control.SIZE_FILL
	name_label.add_theme_font_size_override("font_size", 18)
	name_label.add_theme_color_override("font_color", Color.BLACK)
	name_label.position = Vector2(30, 75)

	slot.add_child(name_label)

	
func _on_mushroom_clicked(index: int, role: String, affiliation: String, type: String, name: String, stats: Dictionary, added_stats: Dictionary, unlocked: bool):
	if unlocked:
		var mushroom_data = {
			"index": index,
			"name": name,
			"role": role,
			"affiliation": affiliation,
			"type": type,
			"stats": stats,
			"added_stats": added_stats
		}
		can_fight(mushroom_data, added_stats.energy)
		
	else:
		show_message("mushroom locked")

func can_fight(mushroom_data, energy: int):
	if energy == 0 && last_scene_name == "level_map":
		show_message("mushroom need rest")
		set_unvalid(mushroom_data)
	else:
		is_select(mushroom_data)

func show_message(message: String):
		choose_label.text = message
		await get_tree().create_timer(1.5).timeout
		choose_label.text = choose_message

func set_unvalid(data: Dictionary):
	set_border_color(data.index, color_unactivate)
	await get_tree().create_timer(1.5).timeout
	set_border_color(data.index, color_normal)

func is_select(data: Dictionary):
	var select = remove_mushroom(data)
	if !select:
		add_mushroom(data)
		
func add_mushroom(data: Dictionary):
	if mushroom_slots_select.size() < GameData.max_amount_mushrooms:
		if GameData.last_scene_name != "main_menu":
			add_numeration(data.index)
		mushroom_slots_select.append(data)
		set_border_color(data.index, color_selected)

func add_numeration(index: int) -> void:
	if index < 0 or index >= mushroom_slots.size():
		return
	
	mushroom_numeration += 1
	var slot = mushroom_slots[index]
	
	var numeration_label = Label.new()
	numeration_label.name = "numeration"
	numeration_label.text = str(mushroom_numeration)
	numeration_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	numeration_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	numeration_label.add_theme_font_size_override("font_size", 18)
	numeration_label.add_theme_color_override("font_color", Color.BLACK)
	numeration_label.position = Vector2(35, 0)
	
	slot.add_child(numeration_label)

func remove_mushroom(data: Dictionary) -> bool:
	if mushroom_slots_select.size() > 0:
		for i in range(mushroom_slots_select.size()):
			var mushroom = mushroom_slots_select[i]
			if mushroom.index == data.index:
				mushroom_slots_select.remove_at(i)
				reset_border_color(data.index)
				remove_numeration(data.index)
				return true
	
	return false

func remove_numeration(index: int):
	if index < 0 or index >= mushroom_slots.size():
		return
	
	var slot = mushroom_slots[index]
	var numeration = slot.get_node_or_null("numeration")
	if numeration and numeration is Label:
		mushroom_numeration -= 1
		if str(mushroom_numeration + 1) != numeration.text:
			set_new_numeration()
	
		numeration.queue_free()

func set_new_numeration():
	for position in range(mushroom_numeration):
		var mushroom_selected = mushroom_slots_select[position]
		var mushroom_slot = mushroom_slots[mushroom_selected.index]
		var numeration_slot = mushroom_slot.get_node_or_null("numeration")
		if numeration_slot and numeration_slot is Label:
			numeration_slot.text = str(position + 1)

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
	if last_scene_name == "main_menu":
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	elif last_scene_name == "level_map":
		get_tree().change_scene_to_file("res://scenes/level_map.tscn")

func _on_continue_pressed():
	GameData.mushrooms_selected = mushroom_slots_select
	mushroom_numeration = 0
	
	if last_scene_name == "level_map" and mushroom_slots_select.size() <= 4 and mushroom_slots_select.size() >= 1:
		_go_to_combat_scene()
	elif last_scene_name == "main_menu" and mushroom_slots_select.size() == 1:
		_go_to_care_scene()
	else:
		print("No hay suficientes hongos")

func _go_to_combat_scene():
	loading_scene = load("res://scenes/loading_screen.tscn").instantiate()
	loading_scene.next_scene_path = "res://scenes/combat.tscn"
	get_tree().root.add_child(loading_scene)

func _go_to_care_scene():
	get_tree().change_scene_to_file("res://scenes/care-mushroom.tscn")
