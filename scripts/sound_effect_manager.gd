extends Node

var sfx_volume: float = 1.0

func _ready():
	# Inicializar con volumen completo
	sfx_volume = 1.0

func play_sound(sound_path: String, volume_scale: float = 1.0):
	var sound_resource = load(sound_path)
	if sound_resource:
		var player = AudioStreamPlayer2D.new()
		add_child(player)
		player.stream = sound_resource
		player.volume_db = linear_to_db(sfx_volume * volume_scale)
		player.play()
		# Eliminar el player cuando termine de reproducir
		await player.finished
		player.queue_free()

func set_sfx_volume(volume: float):
	sfx_volume = clamp(volume, 0.0, 1.0)

func get_sfx_volume() -> float:
	return sfx_volume
