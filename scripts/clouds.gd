extends Node2D

@export var speed_min: float = 40.0  # Velocidad mínima de las nubes
@export var speed_max: float = 80.0  # Velocidad máxima de las nubes
@export var screen_left: float = -200.0  # Límite izquierdo para reaparecer
@export var screen_right: float = 900.0  # Límite derecho para reaparecer
@export var y_min: float = 0.0 # Altura mínima
@export var y_max: float = 900.0  # Altura máxima

func _ready():
	randomize()
	var cloud_count = get_child_count()
	for i in range(cloud_count):
		var cloud = get_child(i)
		
		# Asignar dirección aleatoria: 1 = derecha, -1 = izquierda
		var dir = 1 if randf() > 0.5 else -1
		cloud.set_meta("dir", dir)
		
		# Velocidad aleatoria
		cloud.set_meta("speed", randf_range(speed_min, speed_max))
		
		# Posición horizontal inicial según dirección
		if dir == 1:
			cloud.position.x = randf_range(screen_left, screen_right / 2)
		else:
			cloud.position.x = randf_range(screen_right / 2, screen_right)
		
		# Altura inicial distribuida para evitar choques
		var segment_height = (y_max - y_min) / cloud_count
		cloud.position.y = y_min + segment_height * i + randf() * segment_height


func _process(delta):
	for cloud in get_children():
		var dir = cloud.get_meta("dir")
		var spd = cloud.get_meta("speed")
		
		# Mover la nube
		cloud.position.x += spd * dir * delta

		# Reaparecer al salir de pantalla
		if dir == 1 and cloud.position.x > screen_right:
			cloud.position.x = screen_left
			cloud.position.y = randf_range(y_min, y_max)
		elif dir == -1 and cloud.position.x < screen_left:
			cloud.position.x = screen_right
			cloud.position.y = randf_range(y_min, y_max)
