extends Node2D

@export var speed_min: float = 40.0
@export var speed_max: float = 80.0
@export var screen_left: float = -200.0
@export var screen_right: float = 900.0
@export var y_min: float = 0.0
@export var y_max: float = 900.0

func _ready():
	randomize()
	var cloud_count = get_child_count()
	for i in range(cloud_count):
		var cloud = get_child(i)
		var dir = 1 if randf() > 0.5 else -1
		cloud.set_meta("dir", dir)
		cloud.set_meta("speed", randf_range(speed_min, speed_max))
		
		if dir == 1:
			cloud.position.x = randf_range(screen_left, screen_right / 2)
		else:
			cloud.position.x = randf_range(screen_right / 2, screen_right)
		
		var segment_height = (y_max - y_min) / cloud_count
		cloud.position.y = y_min + segment_height * i + randf() * segment_height
	
	# Configurar slider con verificación
	if has_node("HSlider"):
		var music_manager = get_node("/root/MusicManager")
		if music_manager and music_manager is AudioStreamPlayer2D:
			# Si MusicManager tiene la función get_music_volume
			if music_manager.has_method("get_music_volume"):
				var current_volume = music_manager.get_music_volume()
				$HSlider.value = current_volume * 100
			else:
				# Valor por defecto
				$HSlider.value = 50
	
	var test_node = get_node("/root/MusicManager")
	#if test_node:
		#print("Tipo de MusicManager: ", test_node.get_class())
		#print("¿Tiene set_music_volume? ", test_node.has_method("set_music_volume"))

func _process(delta):
	for cloud in get_children():
		var dir = cloud.get_meta("dir")
		var spd = cloud.get_meta("speed")
		cloud.position.x += spd * dir * delta

		if dir == 1 and cloud.position.x > screen_right:
			cloud.position.x = screen_left
			cloud.position.y = randf_range(y_min, y_max)
		elif dir == -1 and cloud.position.x < screen_left:
			cloud.position.x = screen_right
			cloud.position.y = randf_range(y_min, y_max)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_h_slider_value_changed(value: float) -> void:
	var volume_normalized = value / 100.0
	
	var music_manager = get_node("/root/MusicManager")
	if music_manager and music_manager is AudioStreamPlayer2D:
		# Si tiene el método, usarlo; si no, asignar directamente
		if music_manager.has_method("set_music_volume"):
			music_manager.set_music_volume(volume_normalized)
		else:
			music_manager.volume_db = linear_to_db(volume_normalized)
	else:
		print("MusicManager no disponible o no es AudioStreamPlayer2D")
