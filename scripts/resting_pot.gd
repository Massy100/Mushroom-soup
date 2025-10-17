extends Control

var click_object = false

@onready var rest_stat = get_node("../../../stats/StatsBackground/rest")
@onready var amount = $"resting-pot/amount"

var mushroom_select = MushroomData.mushrooms_selected[0]
var initial_rest = mushroom_select.added_stats.energy
var initial_pots = GameData.objects_amount.pots

func _ready() -> void:
	# Hace que no se detecte el nodo control
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# Carga la cantidad inicial del objeto
	amount.text = str(initial_pots)
	
	#Carga la cantidad inicial de descanso
	rest_stat.text += str(initial_rest)

func _process(_delta: float) -> void:
	if click_object:
		global_position = get_global_mouse_position()
	else:
		global_position = Vector2(120, 830)

func _on_restingopotarea_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if Input.is_action_just_pressed("left_click"):
		click_object = true
	if Input.is_action_just_released("left_click"):
		click_object = false

func _on_restingopotarea_area_entered(_area: Area2D) -> void:
	click_object = false
	decrease_headphones()
	
func decrease_headphones() -> void:
	if initial_pots > 0 and initial_rest < 200:
		initial_pots -= 1
		amount.text = str(initial_pots)
		increment_happiness()

func increment_happiness() -> void:
	initial_rest += 20
	rest_stat.text = "Rest: " + str(initial_rest)
	ControlStats.set_new_rest(initial_rest)
