extends Node
class_name CombatAnimator

signal animation_completed

func animate_attack(attacker: Mushroom, target: Mushroom) -> void:
	if attacker.jump_tween:
		attacker.jump_tween.kill()
	
	var attacker_sprite: Sprite2D = attacker.sprite
	var target_sprite: Sprite2D = target.sprite
	var tween = create_tween()
	
	var original_pos = attacker_sprite.global_position
	
	var offset = Vector2(80, 0)
	if attacker_sprite.global_position.x > target_sprite.global_position.x:
		offset.x = -80
	
	var target_pos = target_sprite.global_position + offset
	
	tween.tween_property(attacker_sprite, "global_position", target_pos, 0.8)
	tween.tween_callback(_flash_target.bind(target))
	tween.tween_interval(1)
	tween.tween_property(attacker_sprite, "global_position", original_pos, 0.8)
	
	await tween.finished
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

func _flash_target(target: Mushroom):
	var flash_tween = create_tween()
	flash_tween.tween_property(target, "modulate", Color.RED, 0.1)
	flash_tween.tween_property(target, "modulate", Color.WHITE, 0.1)
	flash_tween.tween_property(target, "modulate", Color.RED, 0.1)
	flash_tween.tween_property(target, "modulate", Color.WHITE, 0.1)
