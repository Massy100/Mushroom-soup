extends Node2D

@onready var animation_mushroom = $"new-mushroom"
@onready var animation_diamond = $diamond
@onready var affiliation_node = $affiliation
@onready var type_node = $type
@onready var name_node = $"mushroom-name"
@onready var sound_effect = $AudioStreamPlayer2D  # Añade un AudioStreamPlayer2D a la escena

var new_mushroom_data: Dictionary
var affiliation_sprite: Dictionary = MushroomData.mushroom_affiliation_sprites

func _ready():
	# Pausar la música de fondo
	pause_background_music()
	
	# Reproducir efecto de sonido
	if sound_effect and sound_effect.stream != null:
		sound_effect.play()
	
	#Obtine el nuevo hongo
	new_mushroom_data = get_new_mushroom()
	
	#asigna la afiliacion
	setup_affiliation(new_mushroom_data.affiliation)
	
	#asigna el nombre
	setup_name(new_mushroom_data.name)
	
	# Iniciar animaciones
	setup_animation(new_mushroom_data.rol)
	animation_diamond.play("diamond-animation")

func pause_background_music():
	var music_manager = get_node("/root/MusicManager")
	if music_manager and music_manager is AudioStreamPlayer2D:
		music_manager.stream_paused = true

func resume_background_music():
	var music_manager = get_node("/root/MusicManager")
	if music_manager and music_manager is AudioStreamPlayer2D:
		music_manager.stream_paused = false

func get_new_mushroom() -> Dictionary:
	var mushrooms_list = MushroomData.create_combinations()
	var mushroom_index = randi_range(0, MushroomData.total_mushrooms)
	var unlock_new_mushroom = MushroomData.get_mushroom_data(mushroom_index, mushrooms_list)
	if unlock_new_mushroom.unlocked == true:
		return get_new_mushroom()
	
	GameData.mushrooms_unlock.append(unlock_new_mushroom.index)
	return unlock_new_mushroom
	
func setup_animation(rol: String):
	if rol == "dps":
		animation_mushroom.play("animation-dps")
	
	elif  rol == "healer":
		animation_mushroom.play("animation-healer")
		
	elif rol == "tank":
		animation_mushroom.play("animation-tank")

func setup_affiliation(affiliation: String):
	affiliation_node.texture = load(affiliation_sprite[affiliation])

func setup_type(type: String):
	#asigna el sprite de tipo
	pass

func setup_name(name: String):
	name_node.text = name

# Cuando la escena termina (cuando se cierra o cambia)
func _exit_tree():
	resume_background_music()

# Opcional: Si quieres controlar por tiempo de animación
func _on_animation_finished():
	# Esperar un poco antes de cerrar la escena o cambiar
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file("res://scenes/store.tscn")  # Ajusta la ruta


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/store.tscn")
