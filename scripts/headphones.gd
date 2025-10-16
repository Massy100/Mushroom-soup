extends Control

var click_object = false

@onready var amount = $headphones/amount
@onready var happiness_stat = get_node("../../../stats/StatsBackground/happiness") 

var mushroom_select = MushroomData.mushrooms_selected[0]
var initial_happiness = mushroom_select.added_stats.added_atk
var initial_headphones = GameData.objects_amount.headphones

func _ready() -> void:
	# Hace que no se detecte el nodo control
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# Carga la cantidad inicial del objeto
	amount.text = str(initial_headphones)
	
	#Carga la felicidad inicial
	happiness_stat.text += str(initial_happiness)
	
func _process(_delta: float) -> void:
	if click_object:
		global_position = get_global_mouse_position()
	else:
		global_position = Vector2(120, 650)

func _on_headphonesarea_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if Input.is_action_just_pressed("left_click"):
		click_object = true
	if Input.is_action_just_released("left_click"):
		click_object = false

func _on_headphonesarea_area_entered(_area: Area2D) -> void:
	click_object = false
	decrease_headphones()
	
func decrease_headphones() -> void:
	if initial_headphones > 0 and initial_happiness < 200:
		initial_headphones -= 1
		amount.text = str(initial_headphones)
		increment_happiness()

func increment_happiness() -> void:
	initial_happiness += 20
	happiness_stat.text = "Happiness: " + str(initial_happiness)
	ControlStats.set_new_happiness(initial_happiness)
