extends Control
class_name Mushroom

enum Affiliation {
	SETA,
	MOHO,
	LEVADURA
}

enum Role {
	DPS,
	CONTROLADOR,
	TANQUE
}

enum Type {
	VENENO,
	PROPAGACION,
	ALUCINOGENO
}

# Propiedades del personaje
@export var character_name: String = "Mushroom"
@export var affiliation: Affiliation = Affiliation.SETA
@export var role: Role = Role.DPS
@export var type: Type = Type.VENENO
@export var is_ally: bool = true
@export var max_hp: int = 100
@export var current_hp: int = 100

# Referencias visuales
@onready var sprite: Sprite2D = $Sprite2D
@onready var health_bar: ProgressBar = $HealthBar
@onready var name_label: Label = $NameLabel
@onready var collision_area: Area2D = $CollisionArea2D

# Variable para almacenar la escala original
var original_scale: Vector2

# SEÑAL para comunicarse con CombatManager
signal mushroom_clicked(mushroom: Mushroom)

func _ready():
	name_label.text = character_name
	
	if health_bar:
		health_bar.value = 100
		health_bar.modulate = Color.GREEN
	
	# Guardar la escala original del sprite
	if sprite:
		original_scale = sprite.scale
	
	setup_sprite()

func setup_sprite():
	if sprite:
		if is_ally:
			if get_role_name() == "Tanque":
				sprite.texture = load("res://assets/combat/ally-mushroom-2.png")
			else:
				sprite.texture = load("res://assets/combat/ally-mushroom.png")
		else:
			if get_role_name() == "Tanque":
				sprite.texture = load("res://assets/combat/enemy-mushroom-2.png")
			else:
				sprite.texture = load("res://assets/combat/enemy-mushroom-1.png")

# Función para destacar como atacante actual
func set_as_current_attacker(is_current: bool):
	if sprite:
		if is_current:
			sprite.scale = original_scale * 1.3
		else:
			sprite.scale = original_scale
			modulate = Color.WHITE

# Función para resaltar como objetivo disponible
func set_as_available_target(is_available: bool):
	if is_available:
		modulate = Color(1.2, 1.2, 1.2)  # Brillo sutil
	else:
		modulate = Color.WHITE

func get_affiliation_name() -> String:
	match affiliation:
		Affiliation.SETA: return "Seta"
		Affiliation.MOHO: return "Moho"
		Affiliation.LEVADURA: return "Levadura"
	return "Unknown"

func get_role_name() -> String:
	match role:
		Role.DPS: return "DPS"
		Role.CONTROLADOR: return "Controlador"
		Role.TANQUE: return "Tanque"
	return "Unknown"

func get_type_name() -> String:
	match type:
		Type.VENENO: return "Veneno"
		Type.PROPAGACION: return "Propagación"
		Type.ALUCINOGENO: return "Alucinógeno"
	return "Unknown"

func get_art() -> Array:
	return [get_affiliation_name(), get_role_name(), get_type_name()]

func get_full_description() -> String:
	return character_name + " (" + get_affiliation_name() + ", " + get_role_name() + ", " + get_type_name() + ")"

func flash_color(color: Color, duration: float = 0.2):
	var original_modulate = modulate
	var tween = create_tween()
	tween.tween_property(self, "modulate", color, duration / 2)
	tween.tween_property(self, "modulate", original_modulate, duration / 2)

func take_damage(damage: int):
	print(character_name + " recibiría " + str(damage) + " de daño")

func heal(amount: int):
	print(character_name + " se curaría " + str(amount) + " HP")

func update_health_display():
	if health_bar:
		health_bar.value = float(current_hp) / float(max_hp) * 100
		if current_hp < max_hp * 0.3:
			health_bar.modulate = Color.RED
		elif current_hp < max_hp * 0.6:
			health_bar.modulate = Color.YELLOW
		else:
			health_bar.modulate = Color.GREEN

func is_alive() -> bool:
	return true

# MÉTODO ACTUALIZADO - Ahora emite señal en lugar de solo print
func _on_collision_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print(character_name, " fue clickeado!")
		# EMITIR SEÑAL para que CombatManager la escuche
		mushroom_clicked.emit(self)
