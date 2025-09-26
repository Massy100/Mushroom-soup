extends TextureButton
class_name LevelButton

signal level_selected(level_number: int)

@export var level_number: int = 1  # Se configura desde el editor para asignar nivel
var is_unlocked: bool = false

@onready var level_label = $LevelLabel
@onready var level_lock = $LockIcon
@onready var level_check = $CheckIcon

func _ready():
	# Se muestra el número asignado en el botón
	if level_label:
		level_label.text = str(level_number)
	
	# Se conecta la señal de presionado
	pressed.connect(_on_pressed)

func set_unlocked(unlocked: bool):
	is_unlocked = unlocked
	
	if is_unlocked:
		modulate = Color.WHITE
		level_lock.visible = false 
		level_label.visible = true 
		level_check.visible = false
		disabled = false
		
	else:
		modulate = Color.GRAY
		level_lock.visible = true
		level_check.visible = false   
		level_label.visible = false
		disabled = true

func set_check():
	level_check.visible = true
	

func _on_pressed():
	level_selected.emit(level_number)
	get_tree().change_scene_to_file("res://scenes/loading_screen.tscn")
