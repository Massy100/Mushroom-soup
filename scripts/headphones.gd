extends Control

var click_object = false

@onready var amount = $headphones/amount
@onready var happiness_stat = get_node("../../../stats/StatsBackground/happiness")
@onready var desciption = get_node("../../../description")

var mushroom_select: Dictionary = GameData.mushrooms_selected[0]
var initial_happiness: int = mushroom_select.added_stats.added_atk
var initial_headphones: int = GameData.objects_amount.headphones
var added: int = 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	amount.text = str(initial_headphones)
	happiness_stat.text = "Happiness: " + str(initial_happiness)

func _process(_delta: float) -> void:
	if click_object:
		global_position = get_global_mouse_position()
	else:
		global_position = Vector2(120, 650)

func _on_headphonesarea_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventScreenTouch:
		click_object = event.pressed
		set_description()
		
func set_description():
	if click_object:
		desciption.text = ControlStats.objects_descriptions["headphones"] 
	else:
		desciption.text = "Move objects to the mushroom to increase its stats"

func _on_headphonesarea_area_entered(_area: Area2D) -> void:
	click_object = false
	decrease_headphones()

func decrease_headphones() -> void:
	if initial_headphones > 0 and initial_happiness < 200:
		initial_headphones -= 1
		GameData.objects_amount.headphones = initial_headphones
		amount.text = str(initial_headphones)
		increment_happiness()

func increment_happiness() -> void:
	added += 20
	happiness_stat.text = "Happiness: " + str(initial_happiness + added)
	ControlStats.set_new_happiness(added)
