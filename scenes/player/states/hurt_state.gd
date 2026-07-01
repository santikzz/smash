extends PlayerState

const KNOCKBACK_DECAY: float = 600.0

func enter() -> void:
	player.sprite.play("hurt")

func physics_update(delta: float) -> void:
	player.hitstun -= delta
	player.velocity.x = move_toward(player.velocity.x, 0.0, KNOCKBACK_DECAY * delta)
	if player.hitstun > 0.0:
		return
	if not player.is_on_floor():
		state_machine.transition_to("fall")
		return
	state_machine.transition_to("idle")
