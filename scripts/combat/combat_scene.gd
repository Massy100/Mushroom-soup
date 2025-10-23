extends Node

@onready var combat_manager: CombatManager = $CombatManager

func _ready():
	var level_to_load = GameData.selected_level
	var player_allies = MushroomData.mushrooms_selected
	
	print("Cargando nivel...: ", level_to_load)
	
	var success = combat_manager.initialize_combat(level_to_load, player_allies)
	
	if not success:
		print("Error al inicializar el combate")
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		return
	
	combat_manager.attack_animation_completed.connect(_on_attack_completed)
	combat_manager.turn_changed.connect(_on_turn_changed)
	
	#Eliminacion de las pantalla inecesarias
	if get_tree().root.has_node("LoadingScreen"):
		get_tree().root.get_node("LoadingScreen").queue_free()
	
	if get_tree().root.has_node("gallery-mushroom"):
		get_tree().root.get_node("gallery-mushroom").queue_free()
	
func _on_attack_completed(attacker: Mushroom, target: Mushroom):
	print("Ataque completado: ", attacker.character_name, " → ", target.character_name)

func _on_turn_changed(current_mushroom: Mushroom):
	print("Nuevo turno: ", current_mushroom.get_full_description())

func _on_back_pressed() -> void:
	clear_all_scenes()

#func _on_back_pressed() -> void:
	## Eliminar todas las escenas del root
	#for child in get_tree().root.get_children():
		#child.queue_free()
	#
	## Cargar y agregar la nueva escena
	#var level_map = load("res://scenes/level_map.tscn").instantiate()
	#get_tree().root.add_child(level_map)
	#get_tree().current_scene = level_map
	
func clear_all_scenes():
	# Solo eliminar la escena actual
	if get_tree().current_scene:
		get_tree().current_scene.queue_free()
			
	var level_map = load("res://scenes/level_map.tscn").instantiate()
	get_tree().root.add_child(level_map)
	get_tree().current_scene = level_map
