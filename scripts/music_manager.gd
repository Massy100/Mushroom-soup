extends AudioStreamPlayer2D

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	if stream == null:
		print("ERROR: No hay stream de audio asignado")
		return
	
	# FORZAR LOOP MANUAL
	if stream is AudioStreamWAV:
		print("🔧 Configurando loop manual")
		stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
	
	if not finished.is_connected(_on_finished):
		finished.connect(_on_finished)
	
	play()
	print("🎵 MusicManager iniciado - Bucle manual activado")

func _on_finished():
	# LOOP MANUAL - siempre se repite a menos que esté pausado
	if not stream_paused:
		print("🔄 Música terminada, reproduciendo de nuevo (bucle manual)")
		play()
	else:
		print("⏸️ Música terminada pero está PAUSADA, no se repite")

# Función opcional para debug
func get_music_status():
	return {
		"playing": playing,
		"stream_paused": stream_paused
	}
	
# NUEVAS FUNCIONES PARA LOADING SCREEN
func pause_for_loading():
	print("⏸️ Pausando música para pantalla de loading")
	if playing and not stream_paused:
		stream_paused = true
		print("✅ Música pausada para loading")

func resume_after_loading():
	print("▶️ Reanudando música después de loading")
	if stream_paused:
		stream_paused = false
		print("✅ Música reanudada después de loading")
		# Asegurar que esté reproduciéndose
		if not playing:
			play()
