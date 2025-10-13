extends Node2D

@onready var animation_mushroom = $InitialMushroom
@onready var animation_diamond = $Diamond
@onready var sound_effect = $AudioStreamPlayer2D  # Añade un AudioStreamPlayer2D a la escena

func _ready():
	# Pausar la música de fondo
	pause_background_music()
	
	# Reproducir efecto de sonido
	if sound_effect and sound_effect.stream != null:
		sound_effect.play()
	
	# Iniciar animaciones
	animation_mushroom.play("animation-mushroom")
	animation_diamond.play("diamond-animation")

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

# Opcional: Si quieres controlar por tiempo de animación
func _on_animation_finished():
	# Esperar un poco antes de cerrar la escena o cambiar
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file("res://scenes/level_map.tscn")  # Ajusta la ruta


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_map.tscn")
