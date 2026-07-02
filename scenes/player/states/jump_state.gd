extends PlayerState

func enter() -> void:
	var anim := "jump"
	if not player.is_on_floor() and player.sprite.sprite_frames.has_animation("d_jump"):
		anim = "d_jump"
	player.sprite.play(anim)
	player.jump()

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
	if player.velocity.y >= 0:
		state_machine.transition_to("fall")

func air_control() -> void:
	var direction: float = player.input.get_move_axis()
	if not direction:
		return
	player.face(direction < 0)
	player.velocity.x = direction * player.speed
