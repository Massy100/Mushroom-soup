extends Control

var click_object = false

@onready var amount = $"nutrient-bag/amount"
@onready var health_stat = get_node("../../../stats/StatsBackground/health")
@onready var desciption = get_node("../../../description")

var mushroom_select: Dictionary = GameData.mushrooms_selected[0]
var initial_health: int = mushroom_select.added_stats.added_hp
var initial_bags: int = GameData.objects_amount.bags
var added: int = 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	amount.text = str(initial_bags)
	health_stat.text = "Health: " + str(initial_health)

func _process(_delta: float) -> void:
	if click_object:
		global_position = get_global_mouse_position()
	else:
		global_position = Vector2(120, 450)

func _on_nutrientbagarea_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventScreenTouch:
		click_object = event.pressed
		set_description()
		
func set_description():
	if click_object:
		desciption.text = ControlStats.objects_descriptions["bags"] 
	else:
		desciption.text = "Move objects to the mushroom to increase its stats"

func _on_nutrientbagarea_area_entered(_area: Area2D) -> void:
	click_object = false
	decrease_bags()

func decrease_bags() -> void:
	if initial_bags > 0 and initial_health < 200:
		initial_bags -= 1
		GameData.objects_amount.bags = initial_bags
		amount.text = str(initial_bags)
		increment_health()

func increment_health() -> void:
	added += 20
	health_stat.text = "Health: " + str(initial_health + added)
	ControlStats.set_new_health(added)
	
