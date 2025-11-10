extends AudioStreamPlayer2D

var is_paused_by_loading = false
var is_combat_music = false
var was_playing_before_combat: bool = false

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	if stream == null:
		print("ERROR: No hay stream de audio asignado")
		return
	
	if not finished.is_connected(_on_finished):
		finished.connect(_on_finished)
	
	play()
	print("MusicManager iniciado, reproduciendo música")

func _on_finished():
	if not stream_paused and not is_paused_by_loading and not is_combat_music:
		print("Música terminada, reproduciendo de nuevo")
		play()

func set_music_volume(volume: float):
	volume_db = linear_to_db(volume)
	print("Volumen cambiado a: ", volume, " (", volume_db, " dB)")

# MODIFICADO: Solo pausar, no detener
func pause_background_music():
	if playing:
		stream_paused = true
		is_paused_by_loading = true
		print("Música de fondo pausada")

# MODIFICADO: Solo reanudar si estaba pausada
func resume_background_music():
	if stream_paused and is_paused_by_loading:
		stream_paused = false
		is_paused_by_loading = false
		print("Música de fondo reanudada")

# NUEVO: Función específica para combate
func start_combat_music():
	print("=== INICIANDO MÚSICA DE COMBATE ===")
	was_playing_before_combat = playing
	if playing:
		stream_paused = true  # Solo pausar, no detener
	is_combat_music = true
	print("Música global PAUSADA para combate")

# NUEVO: Función para terminar combate
func end_combat_music():
	print("=== TERMINANDO MÚSICA DE COMBATE ===")
	is_combat_music = false
	# NO reanudamos aquí, las pantallas de victoria/derrota se encargarán
	print("Combate terminado, música global lista para reanudarse")

# Función para ver el estado
func get_music_status():
	return {
		"playing": playing,
		"stream_paused": stream_paused,
		"is_paused_by_loading": is_paused_by_loading,
		"is_combat_music": is_combat_music,
		"was_playing_before_combat": was_playing_before_combat
	}
