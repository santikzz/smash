extends PlayerState

const DURATION: float = 0.4
const IFRAMES: float = 0.25
const ROLL_SPEED: float = 260.0

var _time: float = 0.0

func enter() -> void:
	_time = DURATION
	player.dodge_iframes = IFRAMES
	var dir: float = player.input.get_move_axis()
	player.velocity.x = signf(dir) * ROLL_SPEED if dir != 0.0 else 0.0
	player.sprite.play("duck")

func physics_update(delta: float) -> void:
	player.velocity.x = move_toward(player.velocity.x, 0.0, player.speed * delta)
	_time -= delta
	if _time > 0.0:
		return
	if not player.is_on_floor():
		state_machine.transition_to("fall")
		return
	if player.input.get_move_axis():
		state_machine.transition_to("run")
		return
	state_machine.transition_to("idle")
