extends Control

var click_object = false

@onready var rest_stat = get_node("../../../stats/StatsBackground/rest")
@onready var desciption = get_node("../../../description")
@onready var amount = $"resting-pot/amount"

var mushroom_select: Dictionary = GameData.mushrooms_selected[0]
var initial_rest: int = mushroom_select.added_stats.energy
var initial_pots: int = GameData.objects_amount.pots
var added: int = 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	amount.text = str(initial_pots)
	rest_stat.text = "Rest: " + str(initial_rest)

func _process(_delta: float) -> void:
	if click_object:
		global_position = get_global_mouse_position()
	else:
		global_position = Vector2(120, 830)

func _on_restingopotarea_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventScreenTouch:
		click_object = event.pressed
		set_description()
		
func set_description():
	if click_object:
		desciption.text = ControlStats.objects_descriptions["pots"] 
	else:
		desciption.text = "Move objects to the mushroom to increase its stats"

func _on_restingopotarea_area_entered(_area: Area2D) -> void:
	click_object = false
	decrease_pots()

func decrease_pots() -> void:
	if initial_pots > 0 and initial_rest < 200:
		initial_pots -= 1
		GameData.objects_amount.pots = initial_pots
		amount.text = str(initial_pots)
		increment_rest()

func increment_rest() -> void:
	added += 20
	rest_stat.text = "Rest: " + str(initial_rest + added)
	ControlStats.set_new_rest(added)
