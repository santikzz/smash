extends PlayerState

func enter() -> void:
	player.sprite.play("idle")

func physics_update(_delta: float) -> void:
	if not player.is_on_floor():
		state_machine.transition_to("fall")
		return
	if player.input.is_jump_pressed():
		state_machine.transition_to("jump")
		return
	if player.input.is_special_pressed():
		state_machine.transition_to("special")
		return
	if player.input.is_dodge_pressed():
		state_machine.transition_to("dodge")
		return
	if player.input.is_attack_pressed():
		state_machine.transition_to("attack")
		return
	if player.input.get_vertical_axis() > 0.0:
		state_machine.transition_to("duck")
		return
	if player.input.get_move_axis():
		state_machine.transition_to("run")
		return
	player.velocity.x = move_toward(player.velocity.x, 0, player.speed)
