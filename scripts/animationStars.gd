extends Node2D

@onready var sprite1 = $AnimationStarA
@onready var sprite2 = $AnimationStarA2
@onready var sprite3 = $AnimationStarA3
@onready var sprite4 = $AnimationStarB
@onready var sprite5 = $AnimationStarB2
@onready var sprite6 = $AnimationStarB3
@onready var sound_effect = $AudioStreamPlayer2D

func _ready():
	print("=== VICTORY SCREEN CARGADA ===")
	
	# Reproducir animaciones
	sprite1.play()
	sprite2.play()
	sprite3.play()
	sprite4.play()
	sprite5.play()
	sprite6.play()
	
	# Pausar la música de fondo - EXACTAMENTE IGUAL que defeat
	pause_background_music()
	
	# Reproducir efecto de sonido
	if sound_effect and sound_effect.stream != null:
		sound_effect.play()

func pause_background_music():
	# MÉTODO EXACTO igual que defeat
	var music_manager = get_node("/root/MusicManager")
	if music_manager and music_manager is AudioStreamPlayer2D:
		print("Victory: Pausando música de fondo")
		music_manager.stream_paused = true

func resume_background_music():
	# MÉTODO EXACTO igual que defeat
	var music_manager = get_node("/root/MusicManager")
	if music_manager and music_manager is AudioStreamPlayer2D:
		print("Victory: Reanudando música de fondo")
		music_manager.stream_paused = false

# Cuando la escena termina (cuando se cierra o cambia)
func _exit_tree():
	print("Victory: Saliendo de la escena, reanudando música")
	resume_background_music()

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_map.tscn")
