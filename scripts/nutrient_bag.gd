extends Control

var click_object = false

var initial_bags = 10
@onready var amount = $"nutrient-bag/amount"

var initial_health = 0
@onready var health_stat = get_node("../../../stats/StatsBackground/health") 

func _ready() -> void:
	# Hace que no se detecte el nodo control
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# Carga la cantidad inicial del objeto
	amount.text = str(initial_bags)
	
	# Carga la salud inicial del hongo
	health_stat.text += str(initial_health)
	
func _process(_delta: float) -> void:
	if click_object:
		global_position = get_global_mouse_position()
	else:
		global_position = Vector2(120, 450)

func _on_nutrientbagarea_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if Input.is_action_just_pressed("left_click"):
		click_object = true
	if Input.is_action_just_released("left_click"):
		click_object = false

func _on_nutrientbagarea_area_entered(_area: Area2D) -> void:
	click_object = false
	decrease_bags()
	
func decrease_bags() -> void:
	if initial_bags > 0:
		initial_bags -= 1
		amount.text = str(initial_bags)
		increment_health()

func increment_health() -> void:
	initial_health += 20
	health_stat.text = "Health: " + str(initial_health)
