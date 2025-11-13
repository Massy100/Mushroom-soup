extends AudioStreamPlayer2D

func _ready():
	print("=== COMBAT MUSIC MANAGER _ready() ===")
	process_mode = Node.PROCESS_MODE_ALWAYS
	stream = preload("res://audio/Combat Fungi.wav")
	
	# Solo pausar la música de fondo, NO detenerla
	pause_all_background_music()
	
	if not finished.is_connected(_on_finished):
		finished.connect(_on_finished)
	
	play()
	print("🎵 Música de combate iniciada - Música de fondo PAUSADA")

func _on_finished():
	print("🔄 Música de combate en loop")
	play()

func stop_combat_music():
	print("=== COMBAT MUSIC MANAGER stop_combat_music() ===")
	# Reanudar música de fondo (NO reiniciar)
	resume_all_background_music()
	
	stop()
	queue_free()

func pause_all_background_music():
	print("⏸️ PAUSANDO toda la música de fondo...")
	var root = get_tree().root
	var audio_players = find_all_audio_players(root)
	
	for player in audio_players:
		if player != self and player is AudioStreamPlayer2D:
			print("   - Pausando: ", player.name, " (", player.get_path(), ")")
			player.stream_paused = true  # PAUSAR en lugar de DETENER

func resume_all_background_music():
	print("▶️ REANUDANDO música de fondo...")
	var root = get_tree().root
	var audio_players = find_all_audio_players(root)
	
	for player in audio_players:
		if player != self and player is AudioStreamPlayer2D:
			print("   - Reanudando: ", player.name)
			player.stream_paused = false  # REANUDAR

func find_all_audio_players(node: Node) -> Array:
	var players = []
	
	if node is AudioStreamPlayer2D:
		players.append(node)
	
	for child in node.get_children():
		players.append_array(find_all_audio_players(child))
	
	return players
