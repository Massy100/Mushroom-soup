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
var enemy_reserve_mushrooms: Array = []
var selected_attacker: Mushroom = null
var current_level_data: LevelData
var is_replacing_mushroom: bool = false
var dead_ally_mushrooms: Array = []

var turn_manager: TurnManager
var animator: CombatAnimator
var ai_strategies: Dictionary = {}

signal attack_animation_completed(attacker: Mushroom, target: Mushroom)
signal turn_changed(current_mushroom: Mushroom)

@onready var combat_ui: Control = $CombatUI
@onready var message_label: Label = $CombatUI/MessageLabel
@onready var ally_container: HBoxContainer = $CombatUI/AllyContainer
@onready var enemy_container: HBoxContainer = $CombatUI/EnemyContainer
@onready var reserve_container: HBoxContainer = $CombatUI/ReserveContainer

func _ready():
	turn_manager = TurnManager.new()
	animator = CombatAnimator.new()
	add_child(animator)
	
	setup_ai_strategies()
	
	turn_manager.turn_changed.connect(_on_turn_changed)
	animator.animation_completed.connect(_on_animation_completed)
	
	start_combat_music()

func start_combat_music():
	var combat_music_manager = get_node_or_null("CombatMusicManager")
	if combat_music_manager:
		combat_music_manager.play()

func stop_combat_music():
	var combat_music_manager = get_node_or_null("CombatMusicManager")
	if combat_music_manager:
		combat_music_manager.stop_combat_music()
		
func setup_ai_strategies():
	ai_strategies["default"] = EnemyAIStrategy.create_strategy("random")
	ai_strategies["tank"] = EnemyAIStrategy.create_strategy("random")
	ai_strategies["dps"] = EnemyAIStrategy.create_strategy("random")
	ai_strategies["healer"] = EnemyAIStrategy.create_strategy("random")

func initialize_combat(level_number: int, ally_configs: Array = []) -> bool:
	current_level_data = LevelManager.get_level_config(level_number)
	print(level_number)
	
	if not current_level_data:
		print("Error: No se pudo cargar la configuración del nivel ", level_number)
		return false
	
	dead_ally_mushrooms.clear()
	
	clear_mushrooms()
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

func create_enemies_from_config():
	for i in range(current_level_data.enemy_configurations.size()):
		var enemy_config = current_level_data.enemy_configurations[i]
		var mushroom = create_mushroom_from_config(enemy_config, false)
		
		if not mushroom:
			continue
			
		if i < 3:
			enemy_container.add_child(mushroom)
			mushroom.is_active = true
			enemy_mushrooms.append(mushroom)
		else:
			mushroom.is_active = false
			mushroom.visible = false
			enemy_reserve_mushrooms.append(mushroom)


func create_default_allies():
	var default_ally_configs = [
		create_ally_config("Fungi", "fungus", "dps", "poison", CombatStats.ROLE_BASE_STATS["dps"]),
		create_ally_config("Shroom", "mold", "tank", "spread", CombatStats.ROLE_BASE_STATS["tank"])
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
	var mushroom_data = MushroomFactory.create_from_config(config, is_ally)
	var mushroom_scene = preload("res://scenes/mushroom.tscn")
	var mushroom = mushroom_scene.instantiate() as Mushroom

	mushroom.initialize_from_data(mushroom_data)

	if not is_ally and config.ai_strategy:
		var strategy_type = config.ai_strategy
		ai_strategies[mushroom.get_instance_id()] = EnemyAIStrategy.create_strategy(strategy_type)

	mushroom.mushroom_clicked.connect(_on_mushroom_clicked)
	return mushroom


func start_combat():
	turn_manager.initialize(ally_mushrooms, enemy_mushrooms)
	update_message("The battle has begun! Level: " + current_level_data.level_name)
	next_turn()

func _on_mushroom_clicked(clicked_mushroom: Mushroom):
	if current_state != CombatState.SELECTING_TARGET:
		return
	
	if not clicked_mushroom.is_alive():
		update_message(clicked_mushroom.character_name + " is already defeated!")
		return
	
	if clicked_mushroom == selected_attacker:
		return
	
	var valid_targets = enemy_mushrooms if selected_attacker.is_ally else ally_mushrooms
	
	if clicked_mushroom in valid_targets:
		var action = CombatAction.AttackAction.new(selected_attacker, clicked_mushroom)
		execute_action(action)
	elif clicked_mushroom.is_ally and selected_attacker.role == "healer":
		var action = CombatAction.HealAction.new(selected_attacker, clicked_mushroom)
		execute_action(action)
	elif clicked_mushroom.is_ally and selected_attacker.role != "healer":
		update_message(selected_attacker.character_name + ", you are not a healer...")
	else:
		update_message(clicked_mushroom.get_full_description())

func execute_action(action: CombatAction):
	current_state = CombatState.EXECUTING_ATTACK
	
	update_message(action.get_action_name() + "!")
	if action is CombatAction.AttackAction:
		await animator.animate_attack(action.executor, action.target)
	
	if action is CombatAction.AttackAction:
		await handle_attack_action(action)
	elif action is CombatAction.HealAction:
		await handle_heal_action(action)
	
	attack_animation_completed.emit(action.executor, action.target)
	await get_tree().create_timer(0.7).timeout
	next_turn()

func handle_attack_action(action: CombatAction.AttackAction):
	var damage_result = DamageCalculator.calculate_damage(action.executor, action.target)
	var damage_dealt = damage_result["damage"]
	var effectiveness_msg = damage_result["effectiveness_message"]
	
	action.target.take_damage(damage_dealt)
	
	if effectiveness_msg != "":
		await get_tree().create_timer(0.3).timeout
		update_message(effectiveness_msg)
		await get_tree().create_timer(1).timeout
	
	if not action.target.is_alive():
		update_message(action.target.character_name + " has been defeated!")
		await get_tree().create_timer(0.8).timeout
		
		if action.target.is_ally:
			register_dead_ally(action.target)
			
			var was_replaced = await handle_mushroom_replacement(action.target)
			if was_replaced:
				update_message("The replacement mushroom is ready to fight!")
				await get_tree().create_timer(0.5).timeout
		else:
			var replaced = await handle_enemy_replacement(action.target)
			if replaced:
				update_message("A new enemy appears!")
				await get_tree().create_timer(0.5).timeout
	else:
		update_message("Attack completed! Damage dealt: " + str(damage_dealt))

func handle_heal_action(action: CombatAction.HealAction):
	action.execute()
	update_message(action.get_action_name())
	await get_tree().create_timer(1).timeout

func register_dead_ally(mushroom: Mushroom):
	if mushroom and mushroom.is_ally:
		var dead_mushroom_data = {
			"index": get_mushroom_index_from_selected(mushroom),
			"name": mushroom.character_name,
			"role": mushroom.role,
			"affiliation": mushroom.affiliation,
			"type": mushroom.type
		}
		dead_ally_mushrooms.append(dead_mushroom_data)
		print("Registered dead ally: ", mushroom.character_name)

func get_mushroom_index_from_selected(mushroom: Mushroom) -> int:
	for selected_mushroom in GameData.mushrooms_selected:
		if (selected_mushroom.name == mushroom.character_name and 
			selected_mushroom.role == mushroom.role and
			selected_mushroom.affiliation == mushroom.affiliation):
			return selected_mushroom.index
	return -1

func handle_mushroom_replacement(fallen_mushroom: Mushroom) -> bool:
	if reserve_container.get_child_count() == 0:
		return false
	
	is_replacing_mushroom = true
	var reserve_mushroom = reserve_container.get_child(0) as Mushroom
	
	if not reserve_mushroom:
		is_replacing_mushroom = false
		return false
	
	update_message(reserve_mushroom.character_name + " enters combat!")
	
	await animator.animate_replacement(reserve_mushroom, fallen_mushroom, reserve_container, ally_container)
	
	turn_manager.replace_mushroom(fallen_mushroom, reserve_mushroom)
	
	var fallen_ally_index = ally_mushrooms.find(fallen_mushroom)
	if fallen_ally_index != -1:
		ally_mushrooms[fallen_ally_index] = reserve_mushroom
	
	fallen_mushroom.queue_free()
	await get_tree().create_timer(0.5).timeout
	
	is_replacing_mushroom = false
	return true

func handle_enemy_replacement(fallen_enemy: Mushroom) -> bool:
	if fallen_enemy.is_alive():
		return false

	if enemy_reserve_mushrooms.is_empty():
		return false

	is_replacing_mushroom = true
	var reserve_enemy = enemy_reserve_mushrooms.pop_front()
	if not reserve_enemy:
		is_replacing_mushroom = false
		return false

	update_message(reserve_enemy.character_name + " joins the fight!")

	var insert_index := enemy_container.get_children().find(fallen_enemy)
	if insert_index == -1:
		insert_index = enemy_mushrooms.find(fallen_enemy)

	enemy_container.add_child(reserve_enemy)
	if insert_index != -1:
		enemy_container.move_child(reserve_enemy, insert_index)

	reserve_enemy.visible = true
	reserve_enemy.is_active = true

	turn_manager.replace_mushroom(fallen_enemy, reserve_enemy)

	var fallen_index = enemy_mushrooms.find(fallen_enemy)
	if fallen_index != -1:
		enemy_mushrooms[fallen_index] = reserve_enemy

	if is_instance_valid(fallen_enemy):
		fallen_enemy.queue_free()

	await get_tree().create_timer(0.5).timeout
	is_replacing_mushroom = false
	return true

func next_turn():
	await get_tree().create_timer(0.5).timeout
	
	var current_mushroom = turn_manager.next_turn()
	
	if current_mushroom:
		if current_mushroom.is_ally:
			current_state = CombatState.SELECTING_ATTACKER
			update_message(current_mushroom.character_name + "'s turn. Select a target...")
			highlight_current_attacker(current_mushroom)
		else:
			current_state = CombatState.ENEMY_TURN
			highlight_current_attacker(current_mushroom)
			execute_ai_turn(current_mushroom)
		
		check_combat_end()

func _on_turn_changed(current_mushroom: Mushroom):
	print("Turn changed to: ", current_mushroom.character_name)

func _on_animation_completed():
	pass

func check_combat_end():
	var allies_alive = ally_mushrooms.filter(func(m): return m.is_alive()).size()
	var enemies_alive = enemy_mushrooms.filter(func(m): return m.is_alive()).size()
	
	if allies_alive == 0:
		handle_defeat()
	elif enemies_alive == 0:
		handle_victory()

func handle_defeat():
	update_message("You have been defeated!")
	var enemies_alive_list = enemy_mushrooms.filter(func(m): return m.is_alive())
	
	await animator.animate_victory(enemies_alive_list)
	
	stop_combat_music()
	
	apply_energy_penalty_to_dead_mushrooms()
	
	get_tree().change_scene_to_file("res://scenes/defeat_screen.tscn")

func handle_victory():
	var allies_alive_list = ally_mushrooms.filter(func(m): return m.is_alive())
	update_message("Victory! You have defeated all enemies!")
	
	await animator.animate_victory(allies_alive_list)
	
	stop_combat_music()
	
	apply_energy_penalty_to_dead_mushrooms()
	
	if current_level_data.level_number == GameData.max_level:
		GameData.money += current_level_data.coins_reward
		GameData.unlock_next_level()
		if current_level_data.unlock_new_mushroom:
			GameData.last_scene_name = "combat"
			get_tree().change_scene_to_file("res://scenes/obtain_mushroom_scene.tscn")
			return
	else:
		GameData.money += 30
		GameData.save_data()
	
	get_tree().change_scene_to_file("res://scenes/victory_screen.tscn")

func apply_energy_penalty_to_dead_mushrooms():
	if dead_ally_mushrooms.is_empty():
		print("No dead mushrooms to penalize")
		return
	
	for dead_mushroom in dead_ally_mushrooms:
		var mushroom_index = dead_mushroom.index
		
		if mushroom_index == -1:
			print("Could not find index for dead mushroom: ", dead_mushroom.name)
			continue
		
		var current_stats = MushroomRegistry.get_care_stats(mushroom_index)
		
		if current_stats:
			var new_energy = max(0, current_stats.energy - 10)
			
			var updated_stats = {
				"added_hp": current_stats.added_hp,
				"added_atk": current_stats.added_atk,
				"added_def": current_stats.added_def,
				"energy": new_energy
			}
			
			MushroomRegistry.set_care_stats(mushroom_index, updated_stats)
			
			print("Applied energy penalty to ", dead_mushroom.name, 
				  ". Energy: ", current_stats.energy, " -> ", new_energy)
		else:
			print("Could not get stats for mushroom index: ", mushroom_index)
	
	# Guardar los cambios
	GameData.save_data()
	print("Energy penalties applied and saved")
	
func highlight_current_attacker(current_attacker: Mushroom):
	for mushroom in ally_mushrooms + enemy_mushrooms:
		mushroom.set_as_current_attacker(false)
	
	current_attacker.set_as_current_attacker(true)
	selected_attacker = current_attacker
	
	current_state = CombatState.SELECTING_TARGET
	update_message(current_attacker.character_name + "'s turn. Select a target...")
	highlight_available_targets()

func highlight_available_targets():
	var targets = enemy_mushrooms if selected_attacker.is_ally else ally_mushrooms
	
	for mushroom in targets:
		if mushroom.is_alive():
			mushroom.set_as_available_target(true)
		else:
			mushroom.set_as_available_target(false)

func execute_ai_turn(ai_mushroom: Mushroom):
	update_message(ai_mushroom.character_name + " is choosing a target...")
	
	var available_allies = ally_mushrooms.filter(func(m): return m != null and m.is_alive() and m.is_active)
	
	if available_allies.is_empty():
		return

	var strategy = get_ai_strategy_for_mushroom(ai_mushroom)
	var target = strategy.select_target(ai_mushroom, available_allies)
	
	if target and target.is_alive():
		await get_tree().create_timer(0.8).timeout
		var action = CombatAction.AttackAction.new(ai_mushroom, target)
		execute_action(action)
	else:
		await get_tree().create_timer(0.8).timeout
		next_turn()

func get_ai_strategy_for_mushroom(mushroom: Mushroom) -> EnemyAIStrategy:
	var mushroom_id = mushroom.get_instance_id()
	if ai_strategies.has(mushroom_id):
		return ai_strategies[mushroom_id]
	
	if ai_strategies.has(mushroom.role):
		return ai_strategies[mushroom.role]
	
	return ai_strategies["default"]

func update_message(text: String):
	if message_label:
		message_label.text = text
	print("[Combat] " + text)
