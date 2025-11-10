extends AudioStreamPlayer2D

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	if stream is AudioStreamWAV:
		pass  
	
	play()
	
func set_music_volume(volume: float):
	volume_db = linear_to_db(volume)
