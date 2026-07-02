extends PlayerState

func enter() -> void:
	player.sprite.play("run")

func physics_update(_delta: float) -> void:
	if not player.is_on_floor():
		state_machine.transition_to("fall")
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
	if player.input.is_jump_pressed():
		state_machine.transition_to("jump")
		return
	var direction: float = player.input.get_move_axis()
	if not direction:
		state_machine.transition_to("idle")
		return
	player.face(direction < 0)
	player.velocity.x = direction * player.speed
