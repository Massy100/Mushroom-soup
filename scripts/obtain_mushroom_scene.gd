extends Node2D

@onready var animation_mushroom = $"new-mushroom"
@onready var animation_diamond = $diamond
@onready var affiliation_node = $affiliation
@onready var type_node = $type
@onready var name_node = $"mushroom-name"
@onready var sound_effect = $AudioStreamPlayer2D

var new_mushroom_data: Dictionary
var last_scene: String = GameData.last_scene_name

func _ready():
	pause_background_music()
	print(last_scene)
	
	if sound_effect and sound_effect.stream != null:
		sound_effect.play()
	
	if GameData.max_level <= 6 && last_scene == "combat":
		new_mushroom_data = get_specific_mushroom()
	else:
		new_mushroom_data = get_new_mushroom()
	
	setup_name(new_mushroom_data.name)
	setup_affiliation(new_mushroom_data.affiliation)
	setup_type(new_mushroom_data.type)
	setup_animation(new_mushroom_data.role, new_mushroom_data.affiliation)
	animation_diamond.play("diamond-animation")

func pause_background_music():
	var music_manager = get_node_or_null("/root/MusicManager")
	if music_manager and music_manager is AudioStreamPlayer2D:
		music_manager.stream_paused = true

func resume_background_music():
	var music_manager = get_node_or_null("/root/MusicManager")
	if music_manager and music_manager is AudioStreamPlayer2D:
		music_manager.stream_paused = false

func get_new_mushroom() -> Dictionary:
	var mushrooms_list = MushroomRegistry.generate_all_combinations()
	var mushroom_index = randi_range(0, MushroomRegistry.total_mushrooms - 1)
	var unlock_new_mushroom = mushrooms_list[mushroom_index]
	
	if unlock_new_mushroom.unlocked == true or mushroom_index == 18:
		return get_new_mushroom()
	
	MushroomRegistry.unlock_mushroom(unlock_new_mushroom.index)
	SaveManager.save_game()
	
	return unlock_new_mushroom

func get_specific_mushroom() -> Dictionary:
	var mushrooms_list = MushroomRegistry.generate_all_combinations()
	var mushroom_index = LevelManager.level_configurations[GameData.selected_level - 1].mushroom_to_unlock
	var unlock_new_mushroom = mushrooms_list[mushroom_index]
	if unlock_new_mushroom.unlocked == true:
		return {}
	
	MushroomRegistry.unlock_mushroom(unlock_new_mushroom.index)
	SaveManager.save_game()
	
	return unlock_new_mushroom


func setup_animation(role: String, affiliation: String):
	var animation_name = MushroomFactory.get_animation_name(
		MushroomFactory.string_to_role(role),
		MushroomFactory.string_to_affiliation(affiliation)
	)
	
	animation_mushroom.play(animation_name)
	
func setup_affiliation(affiliation: String):
	var sprite_path = MushroomFactory.get_affiliation_sprite_path(
		MushroomFactory.string_to_affiliation(affiliation)
	)
	if not sprite_path.is_empty() and ResourceLoader.exists(sprite_path):
		affiliation_node.texture = load(sprite_path)

func setup_type(type: String):
	var sprite_path = MushroomFactory.get_type_sprite_path(
		MushroomFactory.string_to_type(type)
	)
	if not sprite_path.is_empty() and ResourceLoader.exists(sprite_path):
		type_node.texture = load(sprite_path)

func setup_name(name: String):
	name_node.text = name

func _exit_tree():
	resume_background_music()

func _on_animation_finished():
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file("res://scenes/store.tscn")

func _on_button_pressed() -> void:
	if last_scene == "combat":
		get_tree().change_scene_to_file("res://scenes/level_map.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/store.tscn")
