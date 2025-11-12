extends TextureButton
class_name LevelButton

signal level_selected(level_number: int)

@export var level_number: int = 1  # Se configura desde el editor para asignar nivel
var is_unlocked: bool = false

@onready var level_label = $LevelLabel
@onready var level_lock = $LockIcon
@onready var level_check = $CheckIcon
@onready var level_coins = $Spores
@onready var spore_icon = $SporeIcon

func _ready():
	# Se muestra el número asignado en el botón
	if level_label:
		level_label.text = str(level_number)
	if level_coins:
		level_coins.text = str(LevelManager.level_configurations[level_number].coins_reward)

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
	level_coins.text = "75"
	level_coins.modulate = Color.GRAY
	spore_icon.modulate = Color.GRAY
	

func _on_pressed():
	level_selected.emit(level_number)
