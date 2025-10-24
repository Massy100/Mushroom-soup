extends Control

func _ready():
	# Cargar datos guardados al iniciar
	SaveManager.load_game()
	
	if not get_tree().root.has_node("MusicManager"):
		var music_manager = preload("res://scenes/MusicManager.tscn").instantiate()
		music_manager.name = "MusicManager"
		get_tree().root.add_child.call_deferred(music_manager)

func _on_quit_pressed() -> void:
	SaveManager.save_game()
	get_tree().quit()

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_map.tscn")

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings.tscn")

func _on_store_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/store.tscn")

func _on_care_pressed() -> void:
	GameData.last_scene_name = "main_menu"
	get_tree().change_scene_to_file("res://scenes/gallery-mushroom.tscn")
