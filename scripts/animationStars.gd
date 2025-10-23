extends Node2D

@onready var sprite1 = $AnimationStarA
@onready var sprite2 = $AnimationStarA2
@onready var sprite3 = $AnimationStarA3
@onready var sprite4 = $AnimationStarB
@onready var sprite5 = $AnimationStarB2
@onready var sprite6 = $AnimationStarB3
@onready var sound_effect = $AudioStreamPlayer2D

func _ready():
	sprite1.play()
	sprite2.play()
	sprite3.play()
	sprite4.play()
	sprite5.play()
	sprite6.play()
	
	# Pausar la música de fondo
	pause_background_music()
	
	# Reproducir efecto de sonido
	if sound_effect and sound_effect.stream != null:
		sound_effect.play()
		
func pause_background_music():
	var music_manager = get_node_or_null("/root/MusicManager")
	if music_manager and music_manager.has_method("pause_background_music"):
		music_manager.pause_background_music()
	else:
		print("MusicManager no encontrado o no tiene el método necesario")

func resume_background_music():
	var music_manager = get_node_or_null("/root/MusicManager")
	if music_manager and music_manager.has_method("resume_background_music"):
		music_manager.resume_background_music()
	else:
		print("MusicManager no encontrado o no tiene el método necesario")

# Cuando la escena termina (cuando se cierra o cambia)
func _exit_tree():
	resume_background_music()


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_map.tscn")
