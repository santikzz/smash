extends PlayerState

# shared state. delegates to the character's CharacterSpecial, then locks for a
# short recovery so momentum (e.g. up-special launch) plays out before neutral.

const RECOVER: float = 0.3

var _time: float = 0.0

func enter() -> void:
	_time = RECOVER
	var special: CharacterSpecial = player.stats.special if player.stats else null
	if special == null or not special.execute(player, _dir()):
		_exit()

func physics_update(delta: float) -> void:
	_time -= delta
	if _time <= 0.0:
		_exit()

func _dir() -> String:
	var vertical: float = player.input.get_vertical_axis()
	if vertical < 0.0:
		return "up"
	if vertical > 0.0:
		return "down"
	return "side" if player.input.get_move_axis() != 0.0 else "neutral"

func _exit() -> void:
	player.hitbox.deactivate()
	state_machine.transition_to("idle" if player.is_on_floor() else "fall")
