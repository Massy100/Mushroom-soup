extends Control

var click_object = false

@onready var amount = $"nutrient-bag/amount"
@onready var health_stat = get_node("../../../stats/StatsBackground/health")

var mushroom_select: Dictionary = GameData.mushrooms_selected[0]
var initial_health: int = mushroom_select.added_stats.added_hp
var initial_bags: int = GameData.objects_amount.bags

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	amount.text = str(initial_bags)
	health_stat.text = "Health: " + str(initial_health)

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
	if initial_bags > 0 and initial_health < 200:
		initial_bags -= 1
		GameData.objects_amount.bags = initial_bags
		amount.text = str(initial_bags)
		increment_health()

func increment_health() -> void:
	initial_health += 20
	health_stat.text = "Health: " + str(initial_health)
	ControlStats.set_new_health(initial_health)
	
