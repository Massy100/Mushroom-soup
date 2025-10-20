extends Control
class_name Mushroom

# Propiedades del personaje
@export var character_name: String
@export var affiliation: String
@export var role: String
@export var type: String
@export var is_ally: bool = true
@export var max_hp: int = 100
@export var current_hp: int = 25
@export var damage: int = 25
@export var defense: int = 10
@export var is_alive_: bool = true
@export var is_active: bool = true
@export var energy: int = 100


# Referencias visuales
@onready var sprite: Sprite2D = $Sprite2D
@onready var health_bar: ProgressBar = $HealthBar
@onready var name_label: Label = $NameLabel
@onready var collision_area: Area2D = $CollisionArea2D
@onready var base: TextureRect = $Base
var rol_sprite_ally: Dictionary = MushroomData.mushroom_role_sprites

# Variable para almacenar la escala y posición original 
var original_scale: Vector2
var original_position: Vector2
var jump_tween: Tween 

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
		original_position = sprite.position
	
	setup_sprite()

func setup_sprite():
	if sprite:
		if is_ally:
			sprite.texture = load(get_ally_sprite(role))
		else:
			sprite.texture = load("res://assets/combat/enemy-mushroom-1.png")

func get_ally_sprite(role: String):
	return rol_sprite_ally[role]

# Función para destacar como atacante actual
func set_as_current_attacker(is_current: bool):
	if sprite:
		#if jump_tween:
			#jump_tween.kill()
			#pass
			
		if is_current:
			sprite.scale = original_scale * 1.2
			start_jump_animation()
		else:
			sprite.scale = original_scale
			if jump_tween:
				jump_tween.kill()
			
			#sprite.position = original_positio n

func start_jump_animation():
	jump_tween = create_tween()
	jump_tween.set_loops() 
	
	jump_tween.tween_property(sprite, "position", original_position + Vector2(0, -20), 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	jump_tween.tween_property(sprite, "position", original_position, 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	
	jump_tween.tween_interval(0.2)

# Función para resaltar como objetivo disponible
func set_as_available_target(is_available: bool):
	# Solo aplicar brillo si está vivo
	if not is_alive():
		#modulate = Color(0.3, 0.3, 0.3, 0.5)  # Mantener oscuro
		return
	
	if is_available:
		modulate = Color(1.2, 1.2, 1.2)  # Brillo sutil
	else:
		pass
		#modulate = Color.WHITE
		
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
	print(character_name + " ha muerto!")
	
	# Efecto visual de muerte
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color(0.3, 0.3, 0.3, 0.5), 0.5)
	sprite.visible = false
	
	# Desactivar interacción

func isReserve():
	print(character_name + "está en la reserva!")
	is_active = false
	if base:
		base.visible = false
	if sprite:
		sprite.scale = original_scale * 0.8


# MÉTODO ACTUALIZADO - Ahora emite señal en lugar de solo print
func _on_collision_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print(character_name, " fue clickeado!")
		# EMITIR SEÑAL para que CombatManager la escuche
		mushroom_clicked.emit(self)
