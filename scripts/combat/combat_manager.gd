extends Node
class_name CombatManager

enum CombatState {
	SELECTING_ATTACKER,
	SELECTING_TARGET,
	EXECUTING_ATTACK,
	ENEMY_TURN
}

var current_state: CombatState = CombatState.SELECTING_ATTACKER
var ally_mushrooms: Array
var enemy_mushrooms: Array = []
var selected_attacker: Mushroom = null
var turn_order: Array = []
var current_turn_index: int = 0
var current_level_data: LevelData
var is_replacing_mushroom: bool = false


var stats: Dictionary = MushroomData.combat_stats

var mushroom_role_sprites = {
	"dps": "res://assets/yeast-mushroom.png",
	"healer": "res://assets/fungus-mushroom.png",
	"tank": "res://assets/tank-mushroom.png",
}

var affiliation_advantages = {
	"fungus": "mold",
	"mold": "yeast",
	"yeast": "fungus"
}

var role_advantages = {
	"dps": "healer",
	"healer": "tank",
	"tank": "dps"
}

var type_advantages = {
	"poison": "hallucinogen",
	"hallucinogen": "spread",
	"spread": "poison"
}


signal attack_animation_completed(attacker: Mushroom, target: Mushroom)
signal turn_changed(current_mushroom: Mushroom)

@onready var combat_ui: Control = $CombatUI
@onready var message_label: Label = $CombatUI/MessageLabel
@onready var ally_container: HBoxContainer = $CombatUI/AllyContainer
@onready var enemy_container: HBoxContainer = $CombatUI/EnemyContainer
@onready var reserve_container: HBoxContainer = $CombatUI/ReserveContainer

func _ready():
	pass

func initialize_combat(level_number: int, ally_configs: Array = []) -> bool:
	current_level_data = LevelManager.get_level_config(level_number)
	
	if not current_level_data:
		print("Error: No se pudo cargar la configuración del nivel ", level_number)
		return false
	
	# print("Inicializando combate para nivel: ", current_level_data.level_name)
	
	clear_mushrooms()
	#setup_level_background()
	create_enemies_from_config() 
	
	if ally_configs.is_empty():
		create_default_allies()
	else:
		create_allies_from_config(ally_configs)
	
	start_combat()
	return true

func clear_mushrooms():
	for mushroom in ally_mushrooms + enemy_mushrooms:
		if mushroom and is_instance_valid(mushroom):
			mushroom.queue_free()
	
	ally_mushrooms.clear()
	enemy_mushrooms.clear()

#func setup_level_background():
	#if current_level_data.background_texture and background:
		#background.texture = current_level_data.background_texture

func create_enemies_from_config():
	for enemy_config in current_level_data.enemy_configurations:
		var mushroom = create_mushroom_from_config(enemy_config, false)
		if mushroom:
			enemy_mushrooms.append(mushroom)

func create_default_allies():
	var default_ally_configs = [
		create_ally_config("Fungi", "fungus", "dps", "poison", stats["dps"]),
		create_ally_config("Shroom", "mold", "tank", "spread", stats["tank"])
	]
	create_allies_from_config(default_ally_configs)

func create_ally_config(name: String, affiliation: String, role: String, type: String, stats: Dictionary) -> AllyConfig:
	var config = AllyConfig.new(name, affiliation, stats["hp"])
	config.role = role
	config.type = type
	return config

func create_allies_from_config(ally_configs: Array):
	for i in range(ally_configs.size()):
		var ally_config = ally_configs[i]
		var mushroom = create_mushroom_from_config(ally_config, true)
		if mushroom:
			ally_mushrooms.append(mushroom)
			if i < 3:
				ally_container.add_child(mushroom)
				mushroom.is_active = true
			else:
				reserve_container.add_child(mushroom)
				mushroom.isReserve()

func create_mushroom_from_config(config, is_ally: bool) -> Mushroom:
	var mushroom_scene = preload("res://scenes/mushroom.tscn")
	var mushroom = mushroom_scene.instantiate() as Mushroom
	
	mushroom.character_name = config.name
	mushroom.affiliation = config.affiliation
	mushroom.role = config.role
	mushroom.type = config.type
	mushroom.is_ally = is_ally
	
	if is_ally:
		mushroom.max_hp = config.stats.hp + config.added_stats.added_hp
		mushroom.current_hp = mushroom.max_hp
		mushroom.damage = config.stats.atk + config.added_stats.added_atk
		mushroom.defense = config.stats.def + config.added_stats.added_def
		mushroom.energy = config.added_stats.energy
	else:
		mushroom.max_hp = config.max_hp
		mushroom.current_hp = config.max_hp
		enemy_container.add_child(mushroom)
	
	mushroom.mushroom_clicked.connect(_on_mushroom_clicked)
	
	return mushroom
	
func start_combat():
	create_turn_order()
	current_turn_index = -1
	update_message("¡El combate ha comenzado! Nivel: " + current_level_data.level_name)
	next_turn()

func create_turn_order():
	turn_order.clear()
	var active_ally_mushrooms = []
	for mushroom in ally_mushrooms:
		if mushroom.is_active:
			active_ally_mushrooms.append(mushroom)
	var all_mushrooms = active_ally_mushrooms + enemy_mushrooms
	turn_order = all_mushrooms

func _on_mushroom_clicked(clicked_mushroom: Mushroom):
	# Solo procesar si estamos esperando selección de objetivo
	if current_state != CombatState.SELECTING_TARGET:
		return
	
	# Verificar que el objetivo esté vivo
	if not clicked_mushroom.is_alive():
		update_message(clicked_mushroom.character_name + " ya está derrotado!")
		return
	
	# Determinar si el mushroom clickeado es un objetivo válido
	var valid_targets = enemy_mushrooms if selected_attacker.is_ally else ally_mushrooms
	
	if clicked_mushroom in valid_targets:
		execute_attack(selected_attacker, clicked_mushroom)
		clicked_mushroom.update_health_display()
	elif clicked_mushroom.is_ally and selected_attacker.role == "healer":
		update_message(selected_attacker.character_name + "ha curado a " + clicked_mushroom.character_name) 
	else:
		update_message(clicked_mushroom.character_name + " es un aliado (y no eres healer)!")
		# print("Objetivo no válido: ", clicked_mushroom.character_name)

#func _input(event):
	#if event is InputEventMouseButton and event.pressed:
		#handle_click(event.global_position)

func handle_click(click_position: Vector2):
	match current_state:
		CombatState.SELECTING_TARGET:
			handle_target_selection(click_position)

func handle_target_selection(click_position: Vector2):
	var targets = enemy_mushrooms if selected_attacker.is_ally else ally_mushrooms
	
	for mushroom in targets:
		if is_position_over_mushroom(click_position, mushroom):
			execute_attack(selected_attacker, mushroom)
			return

func is_position_over_mushroom(position: Vector2, mushroom: Mushroom) -> bool:
	var rect = Rect2(mushroom.global_position - Vector2(32, 32), Vector2(64, 64))
	return rect.has_point(position)


func execute_attack(attacker: Mushroom, target: Mushroom):
	current_state = CombatState.EXECUTING_ATTACK
	
	update_message(attacker.character_name + " ataca a " + target.character_name + "!")

	await animate_attack(attacker, target)
	
	var damage_result = calculate_damage(attacker, target)
	var damage_dealt = damage_result["damage"]
	var effectiveness_msg = damage_result["effectiveness_message"]
	
	target.take_damage(damage_dealt)
	
	if effectiveness_msg != "":
		await get_tree().create_timer(0.3).timeout
		update_message(effectiveness_msg)
		await get_tree().create_timer(0.8).timeout

	if not target.is_alive():
		update_message(target.character_name + " ha sido derrotado!")
		await get_tree().create_timer(1.0).timeout
		
		if target.is_ally:
			var was_replaced = await animate_reserve_replacement(target)
			if was_replaced:
				update_message("¡El reemplazo está listo para combatir!")
				await get_tree().create_timer(1.0).timeout
			else:
				pass
		else:
			pass
	else:
		update_message("¡Ataque completado! Daño infligido: " + str(damage_dealt))

	attack_animation_completed.emit(attacker, target)

	await get_tree().create_timer(1.0).timeout

	next_turn()
	
	
func calculate_damage(attacker: Mushroom, defender: Mushroom) -> Dictionary:
	var base_damage = attacker.damage
	
	var affiliation_mod = calculate_attribute_modifier(
		attacker.affiliation, 
		defender.affiliation, 
		affiliation_advantages
	)
	var role_mod = calculate_attribute_modifier(
		attacker.role, 
		defender.role, 
		role_advantages
	)
	var type_mod = calculate_attribute_modifier(
		attacker.type, 
		defender.type, 
		type_advantages
	)
	
	var total_percentage = 1.0 + affiliation_mod + role_mod + type_mod
	var modified_damage = base_damage * total_percentage
	var final_damage = modified_damage * (100.0 / (100.0 + defender.defense))
	var damage_dealt = int(round(final_damage))
	
	var effectiveness_msg = get_effectiveness_message(total_percentage)
	
	return {
		"damage": damage_dealt,
		"effectiveness_message": effectiveness_msg,
		"percentage": total_percentage * 100
	}
	

func get_effectiveness_message(total_percentage: float) -> String:
	var percentage_value = total_percentage * 100
	
	if percentage_value >= 160:
		return "¡Es supereficaz!"
	elif percentage_value >= 130:
		return "¡Es muy eficaz!"
	elif percentage_value <= 70:
		return "No es muy eficaz..."
	elif percentage_value <= 40:
		return "Apenas hizo efecto..."
	else:
		return "Ups..." 
		
		
func calculate_attribute_modifier(attacker_attr: String, defender_attr: String, advantages_dict: Dictionary) -> float:
	var att = attacker_attr.to_lower()
	var def = defender_attr.to_lower()
	
	if advantages_dict.has(att) and advantages_dict[att] == def:
		return 0.30
	
	if advantages_dict.has(def) and advantages_dict[def] == att:
		return -0.30
	
	return 0.0

func animate_attack(attacker_item: Mushroom, target_item: Mushroom):
	if attacker_item.jump_tween:
		attacker_item.jump_tween.kill()
	var attacker: Sprite2D
	var target: Sprite2D
	attacker = attacker_item.sprite
	target = target_item.sprite
	var tween = create_tween()

	var original_pos = attacker.global_position

	var offset = Vector2(80, 0)
	if attacker.global_position.x > target.global_position.x:
		offset.x = -80 

	var target_pos = target.global_position + offset

	# Animación: ir hasta el enemigo
	tween.tween_property(attacker, "global_position", target_pos, 0.8)

	# Flash del objetivo cuando el atacante llega
	tween.tween_callback(flash_target.bind(target_item))
	tween.tween_interval(1)

	# Regresar a su posición original
	tween.tween_property(attacker, "global_position", original_pos, 0.8)

	await tween.finished

func flash_target(target: Mushroom):
	var flash_tween = create_tween()
	flash_tween.tween_property(target, "modulate", Color.RED, 0.1)
	flash_tween.tween_property(target, "modulate", Color.WHITE, 0.1)
	flash_tween.tween_property(target, "modulate", Color.RED, 0.1)
	flash_tween.tween_property(target, "modulate", Color.WHITE, 0.1)


func animate_reserve_replacement(fallen_mushroom: Mushroom) -> bool:
	if reserve_container.get_child_count() == 0:
		return false
	
	is_replacing_mushroom = true
	
	var reserve_mushroom = reserve_container.get_child(0) as Mushroom
	
	if not reserve_mushroom:
		is_replacing_mushroom = false
		return false
	
	var fallen_index = fallen_mushroom.get_index()
	var end_position = fallen_mushroom.global_position
	var start_position = reserve_mushroom.global_position
	
	reserve_mushroom.is_active = true
	if reserve_mushroom.sprite:
		reserve_mushroom.sprite.scale = reserve_mushroom.original_scale
	
	reserve_container.remove_child(reserve_mushroom)
	
	ally_container.add_child(reserve_mushroom)
	ally_container.move_child(reserve_mushroom, fallen_index)
	
	ally_container.remove_child(fallen_mushroom)
	
	reserve_mushroom.global_position = start_position
	
	update_message("¡" + reserve_mushroom.character_name + " entra en combate!")
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(reserve_mushroom, "global_position", end_position, 1.0)
	
	tween.parallel().tween_property(reserve_mushroom, "scale", Vector2(1.2, 1.2), 0.5)
	tween.tween_property(reserve_mushroom, "scale", Vector2(1.0, 1.0), 0.5)
	
	await tween.finished
	
	var fallen_turn_index = turn_order.find(fallen_mushroom)
	if fallen_turn_index != -1:
		turn_order[fallen_turn_index] = reserve_mushroom
	
	var fallen_ally_index = ally_mushrooms.find(fallen_mushroom)
	if fallen_ally_index != -1:
		ally_mushrooms[fallen_ally_index] = reserve_mushroom
	
	fallen_mushroom.queue_free()
	
	await get_tree().create_timer(0.5).timeout
	
	is_replacing_mushroom = false
	return true

func next_turn():
	# Buscar el siguiente hongo vivo
	var attempts = 0
	var max_attempts = turn_order.size()
	await get_tree().create_timer(1.0).timeout
	
	
	while attempts < max_attempts:
		current_turn_index = (current_turn_index + 1) % turn_order.size()
		var current_mushroom = turn_order[current_turn_index]
		
		# Si el hongo está vivo y está activo (no en reserva), es su turno
		if current_mushroom.is_alive() and current_mushroom.is_active:
			turn_changed.emit(current_mushroom)
			
			if current_mushroom.is_ally:
				current_state = CombatState.SELECTING_ATTACKER
				update_message("Turno de " + current_mushroom.character_name + ". Selecciona un objetivo.")
				highlight_current_attacker(current_mushroom)
				
			else:
				current_state = CombatState.ENEMY_TURN
				highlight_current_attacker(current_mushroom)
				execute_ai_turn(current_mushroom)
			check_combat_end()
			return
		attempts += 1
	

func check_combat_end():
	var allies_alive = ally_mushrooms.filter(func(m): return m.is_alive()).size()
	var enemies_alive = enemy_mushrooms.filter(func(m): return m.is_alive()).size()
	if allies_alive == 0:
		update_message("¡Has sido derrotado!")
		enemies_alive = enemy_mushrooms.filter(func(m): return m.is_alive())
		for enemy in enemies_alive:
			enemy.start_jump_animation()
			enemy.sprite.scale = enemy.original_scale
		await get_tree().create_timer(3)
		get_tree().change_scene_to_file("res://scenes/defeat_screen.tscn")
		
	elif enemies_alive == 0:
		allies_alive = ally_mushrooms.filter(func(m): return m.is_alive())
		
		update_message("¡Victoria! Has derrotado a todos los enemigos!")
		for ally in allies_alive:
			ally.start_jump_animation()
			ally.sprite.scale = ally.original_scale
		
		
func highlight_current_attacker(current_attacker: Mushroom):
	# Resetear todos los hongos a su estado normal
	for mushroom in ally_mushrooms + enemy_mushrooms:
		mushroom.set_as_current_attacker(false)
	
	# Destacar el atacante actual con escala aumentada
	current_attacker.set_as_current_attacker(true)
	selected_attacker = current_attacker
	
	current_state = CombatState.SELECTING_TARGET
	update_message("Turno de " + current_attacker.character_name + ". Selecciona un objetivo enemigo.")
	highlight_available_targets()


func highlight_available_targets():
	var targets = enemy_mushrooms if selected_attacker.is_ally else ally_mushrooms
	
	for mushroom in targets:
		if mushroom.is_alive():  # Solo hongos vivos
			mushroom.set_as_available_target(true)
		else:
			mushroom.set_as_available_target(false)

func execute_ai_turn(ai_mushroom: Mushroom):
	update_message(ai_mushroom.character_name + " está eligiendo objetivo...")

	var available_allies = ally_mushrooms.filter(func(m): return m != null and m.is_alive() and m.is_active)
	
	if available_allies.size() > 0:
		var target = available_allies[randi() % available_allies.size()]
		if target.is_alive_:
			await get_tree().create_timer(1.5).timeout
			execute_attack(ai_mushroom, target)
		else:
			await get_tree().create_timer(1.5).timeout
			execute_ai_turn(ai_mushroom)

func update_message(text: String):
	if message_label:
		message_label.text = text
	print("[Combat] " + text)
