extends PlayerState

func enter() -> void:
	player.sprite.play("hurt")

func physics_update(delta: float) -> void:
	player.hitstun -= delta
	if player.hitstun > 0.0:
		return
	if not player.is_on_floor():
		state_machine.transition_to("fall")
		return
	state_machine.transition_to("idle")
