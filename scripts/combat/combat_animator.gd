extends Node
class_name CombatAnimator

signal animation_completed

func animate_attack(attacker: Mushroom, target: Mushroom) -> void:
	if attacker.jump_tween:
		attacker.jump_tween.kill()
		
	var attacker_sprite: Sprite2D = attacker.sprite
	var target_sprite: Sprite2D = target.sprite
	var weapon_sprite: Sprite2D = attacker.weapon_sprite
	
	# AGREGAR EFECTO DE SONIDO SEGÚN EL ROL
	var sound_effect: AudioStream
	if attacker.role == "dps":
		sound_effect = preload("res://audio/Sword Mush.wav")
	elif attacker.role == "healer":
		sound_effect = preload("res://audio/Crosier Mush.wav")
	elif attacker.role == "tank":
		sound_effect = preload("res://audio/Shield Mush.wav")
	
	if sound_effect:
		var audio_player = AudioStreamPlayer.new()
		add_child(audio_player)
		audio_player.stream = sound_effect
		audio_player.play()
		audio_player.finished.connect(audio_player.queue_free)
	
	attacker_sprite.z_index = 1
	var tween = create_tween()
	var original_pos = attacker_sprite.global_position
	
	var offset = Vector2(80, 0)
	
	var target_pos = target_sprite.global_position + offset
	
	# El arma se muestra
	if weapon_sprite:
		attacker.show_weapon(true)
	
	# El hongo atacante se dirige hacia el enemigo
	tween.tween_property(attacker_sprite, "global_position", target_pos, 0.4) 
	
	# El arma se dirige hacia abajo
	if weapon_sprite:
		tween.tween_property(weapon_sprite, "rotation", deg_to_rad(-30), 0.15)
	
	# El hongo atacado tiene la animación de recibir daño (flash)
	tween.tween_callback(_flash_target.bind(target))
	tween.tween_interval(0.7)
	
	# El arma regresa a su posición
	if weapon_sprite:
		tween.tween_property(weapon_sprite, "rotation", deg_to_rad(45), 0.2)
	
	# El hongo atacante regresa a su posición original
	tween.tween_property(attacker_sprite, "global_position", original_pos, 0.4)
	
	# Se oculta el arma del atacante
	if weapon_sprite:
		tween.tween_callback(func(): attacker.show_weapon(false))
	
	await tween.finished
	attacker_sprite.z_index = 0
	
	animation_completed.emit()

func animate_replacement(reserve_mushroom: Mushroom, fallen_mushroom: Mushroom, reserve_container: Control, ally_container: Control) -> void:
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
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(reserve_mushroom, "global_position", end_position, 1.0)
	tween.parallel().tween_property(reserve_mushroom, "scale", Vector2(1.2, 1.2), 0.5)
	tween.tween_property(reserve_mushroom, "scale", Vector2(1.0, 1.0), 0.5)
	
	await tween.finished
	animation_completed.emit()

func animate_victory(winners: Array) -> void:
	for mushroom in winners:
		if mushroom.is_alive():
			mushroom.start_jump_animation()
			mushroom.sprite.scale = mushroom.original_scale
	
	await get_tree().create_timer(3.0).timeout
	animation_completed.emit()

func _flash_target(target: Mushroom):
	var flash_tween = create_tween()
	flash_tween.tween_property(target, "modulate", Color.RED, 0.1)
	flash_tween.tween_property(target, "modulate", Color.WHITE, 0.1)
	flash_tween.tween_property(target, "modulate", Color.RED, 0.1)
	flash_tween.tween_property(target, "modulate", Color.WHITE, 0.1)
