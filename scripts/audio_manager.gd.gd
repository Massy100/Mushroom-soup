extends Node
class_name AudioManager

# Diccionario para almacenar los efectos de sonido
var sound_effects: Dictionary = {}

# Cola de reproducción para evitar superposición
var audio_players: Array[AudioStreamPlayer] = []
const MAX_CONCURRENT_SOUNDS = 5

func _ready():
	# Precargar los efectos de sonido de los hongos
	sound_effects = {
		"sword": preload("res://audio/sword mush.wav"),
		"crosier": preload("res://audio/crosier mush.wav"),
		"shield": preload("res://audio/shield mush.wav")
	}
	
	# Crear varios AudioStreamPlayers para sonidos concurrentes
	for i in range(MAX_CONCURRENT_SOUNDS):
		var player = AudioStreamPlayer.new()
		add_child(player)
		audio_players.append(player)

func play_sound_effect(sound_name: String):
	var stream = sound_effects.get(sound_name)
	if stream:
		# Buscar un reproductor disponible
		for player in audio_players:
			if not player.playing:
				player.stream = stream
				player.play()
				break

# Métodos específicos para cada tipo de ataque
func play_sword_attack():
	play_sound_effect("sword")

func play_crosier_attack():
	play_sound_effect("crosier")

func play_shield_attack():
	play_sound_effect("shield")
