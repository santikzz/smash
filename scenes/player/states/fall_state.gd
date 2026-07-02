extends PlayerState

func enter() -> void:
	player.sprite.play("fall")

func physics_update(_delta: float) -> void:
	if player.input.is_special_pressed():
		state_machine.transition_to("special")
		return
	if player.input.is_attack_pressed():
		state_machine.transition_to("attack")
		return
	if player.input.is_jump_pressed() and player.can_jump():
		state_machine.transition_to("jump")
		return
	air_control()
	if not player.is_on_floor():
		return
	if player.input.get_move_axis():
		state_machine.transition_to("run")
		return
	state_machine.transition_to("idle")

func air_control() -> void:
	var direction: float = player.input.get_move_axis()
	if not direction:
		return
	player.face(direction < 0)
	player.velocity.x = direction * player.speed
