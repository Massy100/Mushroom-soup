extends Node2D

@onready var sound_effect = $AudioStreamPlayer2D
@onready var cauldron_sprite: AnimatedSprite2D = $cauldron

func _ready():
	#reproduce el sprite 
	cauldron_sprite.play("cauldron-animation")
	
	# Pausar la música de fondo
	pause_background_music()
	
	# Reproducir efecto de sonido
	if sound_effect and sound_effect.stream != null:
		sound_effect.play()
		

func pause_background_music():
	var music_manager = get_node("/root/MusicManager")
	if music_manager and music_manager is AudioStreamPlayer2D:
		music_manager.stream_paused = true

func resume_background_music():
	var music_manager = get_node("/root/MusicManager")
	if music_manager and music_manager is AudioStreamPlayer2D:
		music_manager.stream_paused = false

# Cuando la escena termina (cuando se cierra o cambia)
func _exit_tree():
	resume_background_music()

func _on_continue_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_map.tscn")
