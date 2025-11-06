extends Control
class_name Mushroom

# Propiedades del personaje
@export var character_name: String
@export var affiliation: String
@export var role: String
@export var type: String
@export var is_ally: bool = true
@export var max_hp: int = 100
@export var current_hp: int = 100
@export var damage: int = 25
@export var defense: int = 10
@export var is_active: bool = true
@export var energy: int = 100

# Referencias visuales
@onready var sprite: Sprite2D = $mushroom
@onready var type_node: Sprite2D = $type
@onready var health_bar: ProgressBar = $HealthBar
@onready var name_label: Label = $NameLabel
@onready var collision_area: Area2D = $CollisionArea2D
@onready var base: TextureRect = $Base
@onready var weapon_sprite: Sprite2D = $mushroom/WeaponSprite


var original_scale: Vector2
var original_position: Vector2
var jump_tween: Tween 

signal mushroom_clicked(mushroom: Mushroom)

func _ready():
	name_label.text = character_name
	
	health_bar.min_value = 0
	health_bar.max_value = max_hp
	health_bar.value = current_hp
	health_bar.show_percentage = false
	
	if sprite:
		original_scale = sprite.scale
		original_position = sprite.position
		
	if weapon_sprite:
		weapon_sprite.visible = false
	
	setup_sprite_mushroom()
	setup_sprite_type()
	if weapon_sprite and not role.is_empty():
		setup_weapon(role)
	
func initialize_from_data(data: MushroomData) -> void:
	character_name = data.mushroom_name
	affiliation = data.get_affiliation_string()
	role = data.get_role_string()
	type = data.get_type_string()
	is_ally = data.is_ally
	
	max_hp = int(data.get_total_hp())
	current_hp = max_hp
	damage = int(data.get_total_attack())
	defense = int(data.get_total_defense())
	energy = data.energy
	
	if is_instance_valid(name_label):
		name_label.text = character_name
	
	if is_instance_valid(health_bar):
		health_bar.max_value = max_hp
		health_bar.value = current_hp
	
	if is_instance_valid(sprite):
		original_scale = sprite.scale
		original_position = sprite.position
	
	setup_sprite_from_data(data)
	setup_weapon(role)

func setup_sprite_from_data(data: MushroomData):
	if not sprite:
		return
	var sprite_path = data.base_sprite_path
	
	if not sprite_path.is_empty() and ResourceLoader.exists(sprite_path):
		sprite.texture = load(sprite_path)
		if not is_ally:
			sprite.modulate = Color(0.8, 0.5, 1.0)


func setup_weapon(role: String):
	if not weapon_sprite or not is_instance_valid(weapon_sprite):
		push_warning("weapon_sprite no está disponible")
		return
	var sprite_path = MushroomFactory.get_weapon_sprite_path(
		MushroomFactory.string_to_role(role)
	)
	if not sprite_path.is_empty() and ResourceLoader.exists(sprite_path):
		weapon_sprite.texture = load(sprite_path)
		if role == 'tank':
			weapon_sprite.scale *= Vector2(0.9, 0.9)
			weapon_sprite.global_position += Vector2(-15, 20)
		
func setup_sprite_mushroom():
	if not sprite:
		return
	var sprite_path = MushroomFactory.get_base_sprite_path_from_strings(role, affiliation)
	if not sprite_path.is_empty() and ResourceLoader.exists(sprite_path):
		sprite.texture = load(sprite_path)
		if not is_ally:
			sprite.modulate = Color(0.8, 0.5, 1.0)

func setup_sprite_type():
	if type_node:
		var sprite_path = MushroomFactory.get_type_sprite_path(
			MushroomFactory.string_to_type(type)
		)
		if not sprite_path.is_empty() and ResourceLoader.exists(sprite_path):
			type_node.texture = load(sprite_path)

func set_as_current_attacker(is_current: bool):
	if sprite:
		if is_current:
			sprite.scale = original_scale * 1.2
			start_jump_animation()
		else:
			sprite.scale = original_scale
			if jump_tween:
				jump_tween.kill()
			sprite.position = original_position

func start_jump_animation():
	jump_tween = create_tween()
	jump_tween.set_loops()
	
	jump_tween.tween_property(sprite, "position", original_position + Vector2(0, -20), 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	jump_tween.tween_property(sprite, "position", original_position, 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	jump_tween.tween_interval(0.2)

func set_as_available_target(is_available: bool):
	if not is_alive():
		return

func get_art() -> Array:
	return [affiliation, role, type]

func get_full_description() -> String:
	return character_name + " (" + affiliation + ", " + role + ", " + type + ")"

func flash_color(color: Color, duration: float = 0.2):
	var original_modulate = modulate
	var tween = create_tween()
	tween.tween_property(self, "modulate", color, duration / 2)
	tween.tween_property(self, "modulate", original_modulate, duration / 2)

func take_damage(damage_amount: int):
	current_hp = max(0, current_hp - damage_amount)
	update_health_display()
	flash_color(Color.RED, 0.3)
	
	if current_hp <= 0:
		die()

func show_weapon(show: bool):
	if weapon_sprite:
		weapon_sprite.visible = show

func reset_weapon_position():
	if weapon_sprite:
		weapon_sprite.rotation = 0
		weapon_sprite.position = Vector2.ZERO

func heal(amount: int):
	current_hp = min(max_hp, current_hp + amount)
	update_health_display()
	flash_color(Color.GREEN, 0.3)

func update_health_display():
	if health_bar:
		var tween = create_tween()
		tween.tween_property(health_bar, "value", current_hp, 0.3)
		
		var health_percent = float(current_hp) / float(max_hp)
		var target_color: Color
		if health_percent < 0.25:
			target_color = Color.ORANGE
		elif health_percent < 0.6:
			target_color = Color.YELLOW
		else:
			target_color = Color.GREEN
		
		tween.parallel().tween_property(health_bar, "modulate", target_color, 0.2)

func is_alive() -> bool:
	return current_hp > 0

func die():
	current_hp = 0
	sprite.visible = false

func isReserve():
	is_active = false
	if sprite:
		sprite.scale = original_scale * 0.8
	if base:
		base.texture = load("res://assets/combat/reserve-base.png")

func _on_collision_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		mushroom_clicked.emit(self)
