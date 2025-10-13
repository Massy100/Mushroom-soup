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
@export var damage: int = 35
@export var is_alive_: bool = true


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
	
	health_bar.min_value = 0
	health_bar.max_value = max_hp  # Importante: debe ser el max_hp
	health_bar.value = current_hp
	health_bar.show_percentage = false

	if health_bar:
		health_bar.max_value = max_hp
		health_bar.value = current_hp
	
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
			sprite.scale = original_scale * 1.2
		else:
			sprite.scale = original_scale
			modulate = Color.WHITE

# Función para resaltar como objetivo disponible
func set_as_available_target(is_available: bool):
	# Solo aplicar brillo si está vivo
	if not is_alive():
		modulate = Color(0.3, 0.3, 0.3, 0.5)  # Mantener oscuro
		return
	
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

func take_damage(damage_amount: int):
	current_hp = max(0, current_hp - damage_amount)
	update_health_display()

	# Efecto visual de impacto
	flash_color(Color.RED, 0.3)

	print(character_name + " recibió " + str(damage_amount) + " de daño. HP: " + str(current_hp) + "/" + str(max_hp))

	if current_hp <= 0:
		die()
		
func heal(amount: int):
	current_hp = min(max_hp, current_hp + amount)
	update_health_display()
	# Efecto visual de curación
	flash_color(Color.GREEN, 0.3)

	print(character_name + " se curó " + str(amount) + " HP. HP: " + str(current_hp) + "/" + str(max_hp))


func update_health_display():
	if health_bar:
		# Animación suave del valor
		var tween = create_tween()
		tween.tween_property(health_bar, "value", current_hp, 0.3)
		
		# Cambiar color según porcentaje de vida
		var health_percent = float(current_hp) / float(max_hp)
		var target_color: Color
		if health_percent < 0.25:
			target_color = Color.RED
		elif health_percent < 0.6:
			target_color = Color.YELLOW
		else:
			target_color = Color.GREEN
		
		tween.parallel().tween_property(health_bar, "modulate", target_color, 0.2)

func is_alive() -> bool:
	return current_hp > 0

func die():
	current_hp = 0
	print(character_name + " ha muerto!")
	
	# Efecto visual de muerte
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color(0.3, 0.3, 0.3, 0.5), 0.5)
	
	# Desactivar interacción


# MÉTODO ACTUALIZADO - Ahora emite señal en lugar de solo print
func _on_collision_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print(character_name, " fue clickeado!")
		# EMITIR SEÑAL para que CombatManager la escuche
		mushroom_clicked.emit(self)
