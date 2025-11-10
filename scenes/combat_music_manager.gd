extends AudioStreamPlayer2D

func _ready():
	print("=== COMBAT MUSIC MANAGER _ready() ===")
	process_mode = Node.PROCESS_MODE_ALWAYS
	stream = preload("res://audio/Combat Fungi.wav")
	
	# Pausar música global (no detener)
	var global_music = get_global_music_manager()
	if global_music:
		print("Pausando música global para combate...")
		if global_music.has_method("start_combat_music"):
			global_music.start_combat_music()
		else:
			global_music.stream_paused = true
		print("Estado después de pausar: ", global_music.get_music_status())
	else:
		print("ERROR: Global Music Manager NO encontrado")
	
	if not finished.is_connected(_on_finished):
		finished.connect(_on_finished)
	
	play()
	print("Música de combate iniciada")

func _on_finished():
	print("Música de combate terminada, reproduciendo de nuevo")
	play()

func stop_combat_music():
	print("=== COMBAT MUSIC MANAGER stop_combat_music() ===")
	var global_music = get_global_music_manager()
	if global_music:
		print("Notificando fin de combate al manager global...")
		if global_music.has_method("end_combat_music"):
			global_music.end_combat_music()
		# NO reanudamos la música global aquí, lo harán las pantallas
	else:
		print("ERROR: Global Music Manager NO encontrado al detener")
	stop()
	queue_free()

func get_global_music_manager():
	var manager = get_node_or_null("/root/MusicManager")
	if manager:
		print("Global Music Manager encontrado en path: /root/MusicManager")
	else:
		print("ERROR: Global Music Manager NO encontrado en /root/MusicManager")
	return manager
