extends Control

var click_object = false

@onready var clean_stat = get_node("../../../stats/StatsBackground/clean")
@onready var desciption = get_node("../../../description")
@onready var amount = $sponge/amount

var mushroom_select: Dictionary = GameData.mushrooms_selected[0]
var initial_clean: int = mushroom_select.added_stats.added_def
var initial_sponges: int = GameData.objects_amount.sponges
var added: int = 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	amount.text = str(initial_sponges)
	clean_stat.text = "Cleaning: " + str(initial_clean)

func _process(_delta: float) -> void:
	if click_object:
		global_position = get_global_mouse_position()
	else:
		global_position = Vector2(120, 1010)

func _on_spongearea_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventScreenTouch:
		click_object = event.pressed
		set_description()

func set_description():
	if click_object:
		desciption.text = ControlStats.objects_descriptions["sponges"] 
	else:
		desciption.text = "Move objects to the mushroom to increase its stats"

func _on_spongearea_area_entered(_area: Area2D) -> void:
	click_object = false
	decrease_sponges()

func decrease_sponges() -> void:
	if initial_sponges > 0 and initial_clean < 200:
		initial_sponges -= 1
		GameData.objects_amount.sponges = initial_sponges
		amount.text = str(initial_sponges)
		increment_clean()

func increment_clean() -> void:
	added += 20
	clean_stat.text = "Cleaning: " + str(initial_clean + added)
	ControlStats.set_new_clean(added)
	
