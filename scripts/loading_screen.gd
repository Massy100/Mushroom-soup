extends Control
class_name LoadingScreen

# Referencias a los nodos
@onready var progress_bar = $LoadingProgressBar
@onready var loading_text = $LoadingText
@onready var timer = $Timer
@onready var sound_effect = $AudioStreamPlayer2D

# Configuración
const LOADING_TIME = 2.0  # 4 segundos
var next_scene_path: String

# Variable para el tween
var loading_tween: Tween

func _ready():
	setup_loading_bar()
	start_loading()
	# Pausar la música de fondo
	pause_background_music()
	
	# Reproducir efecto de sonido
	if sound_effect and sound_effect.stream != null:
		sound_effect.play()

func setup_loading_bar():
	# Configurar la barra de progreso
	progress_bar.value = 0
	progress_bar.max_value = 100
	
	# Texto inicial (opcional)
	if loading_text:
		loading_text.text = "Loading... 0%"

func start_loading():
	loading_tween = create_tween()
	
	# Se puede cambiar a otras curvas
	loading_tween.set_ease(Tween.EASE_IN_OUT)
	loading_tween.set_trans(Tween.TRANS_SINE)
	
	# Para animar la barra de progreso de 0 a 100
	loading_tween.tween_method(update_loading_bar, 0.0, 100.0, LOADING_TIME)
	
	# Cuando termine la animación, cambiar de escena
	loading_tween.finished.connect(_on_loading_complete)

func update_loading_bar(value: float):
	# Actualizar la barra de progreso
	progress_bar.value = value
	
	# Actualizar texto con el porcentaje actual
	if loading_text:
		var percentage = int(value)
		loading_text.text = "Loading... " + str(percentage) + "%"

func _on_loading_complete():
	# Asegurar que la barra esté completamente llena
	progress_bar.value = 100
	
	if loading_text:
		loading_text.text = "Completed!"
	
	# Pequeña pausa antes de cambiar de escena para mejor transición
	await get_tree().create_timer(0.4).timeout
	
	# Reanudar música antes de cambiar de escena
	resume_background_music()
	
	# Cambiar a la siguiente escena
	if next_scene_path:
		get_tree().change_scene_to_file(next_scene_path)
	else:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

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
