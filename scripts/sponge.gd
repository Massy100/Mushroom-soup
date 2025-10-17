extends Control

var click_object = false

@onready var clean_stat = get_node("../../../stats/StatsBackground/clean")
@onready var amount = $sponge/amount

var mushroom_select = MushroomData.mushrooms_selected[0]
var initial_clean = mushroom_select.added_stats.added_def
var initial_sponges = GameData.objects_amount.sponges

func _ready() -> void:
	# Hace que no se detecte el nodo control
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# Carga la cantidad inicial del objeto
	amount.text = str(initial_sponges)
	
	#Carga la cantidad inicial de limpieza
	clean_stat.text += str(initial_clean)
	
func _process(_delta: float) -> void:
	if click_object:
		global_position = get_global_mouse_position()
	else:
		global_position = Vector2(120, 1010)

func _on_spongearea_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if Input.is_action_just_pressed("left_click"):
		click_object = true
	if Input.is_action_just_released("left_click"):
		click_object = false

func _on_spongearea_area_entered(_area: Area2D) -> void:
	click_object = false
	decrease_headphones()
	
func decrease_headphones() -> void:
	if initial_sponges > 0:
		initial_sponges -= 1
		amount.text = str(initial_sponges)
		increment_happiness()

func increment_happiness() -> void:
	initial_clean += 20
	clean_stat.text = "Cleaning: " + str(initial_clean)
	ControlStats.set_new_clean(initial_clean)
