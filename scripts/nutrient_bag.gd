extends Control

var click_object = false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	
func _process(_delta: float) -> void:
	if click_object:
		global_position = get_global_mouse_position()
	else:
		global_position = Vector2(135, 400)

func _on_nutrientbagarea_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if Input.is_action_just_pressed("left_click"):
		click_object = true
	if Input.is_action_just_released("left_click"):
		click_object = false
