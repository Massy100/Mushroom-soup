extends AudioStreamPlayer2D

var is_paused_by_loading = false

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Asegurar que el stream esté cargado
	if stream == null:
		print("ERROR: No hay stream de audio asignado")
		return
	
	# Conectar y reproducir
	if not finished.is_connected(_on_finished):
		finished.connect(_on_finished)
	
	play()
	print("MusicManager iniciado, reproduciendo música")

func _on_finished():
	if not stream_paused and not is_paused_by_loading:
		print("Música terminada, reproduciendo de nuevo")
		play()

func set_music_volume(volume: float):
	volume_db = linear_to_db(volume)
	print("Volumen cambiado a: ", volume, " (", volume_db, " dB)")

# Nuevas funciones para pausar/reanudar desde otras escenas
func pause_background_music():
	if playing:
		stream_paused = true
		is_paused_by_loading = true
		print("Música de fondo pausada")

func resume_background_music():
	if stream_paused and is_paused_by_loading:
		stream_paused = false
		is_paused_by_loading = false
		print("Música de fondo reanudada")

# Función para ver el estado (útil para debug)
func get_music_status():
	return {
		"playing": playing,
		"stream_paused": stream_paused,
		"is_paused_by_loading": is_paused_by_loading
	}
