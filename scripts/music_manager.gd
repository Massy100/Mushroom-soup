extends AudioStreamPlayer2D

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	finished.connect(_on_finished)
	play()
	
func _on_finished():
	if not stream_paused:
		play()
	
func set_music_volume(volume: float):
	volume_db = linear_to_db(volume)
