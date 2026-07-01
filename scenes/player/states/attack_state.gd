extends PlayerState

var finished: bool = false

func enter() -> void:
	finished = false
	var grounded := player.is_on_floor()
	if grounded:
		player.velocity.x = 0
	var move := _pick_move(grounded)
	if move == null:
		state_machine.transition_to("idle" if grounded else "fall")
		return
	player.aim_hitbox(move.hitbox_pos)
	player.hitbox.configure(move.damage, move.angle, move.kb_base, move.kb_scale)
	player.sprite.play(move.animation)
	player.hitbox.activate()
	player.sprite.animation_finished.connect(_on_finished, CONNECT_ONE_SHOT)

func physics_update(_delta: float) -> void:
	if not finished:
		return
	player.hitbox.deactivate()
	if not player.is_on_floor():
		state_machine.transition_to("fall")
		return
	if player.input.get_move_axis():
		state_machine.transition_to("run")
		return
	state_machine.transition_to("idle")

func _pick_move(grounded: bool) -> MoveData:
	if player.stats == null:
		return null
	var moves: Dictionary = player.stats.moves
	var key := _pick_key(grounded)
	if moves.has(key):
		return moves[key]
	# fall back to the neutral option so partial movesets still swing
	var neutral := "jab" if grounded else "nair"
	return moves.get(neutral)

func _pick_key(grounded: bool) -> String:
	var vertical: float = player.input.get_vertical_axis()
	var horizontal: float = player.input.get_move_axis()
	if grounded:
		if vertical < 0:
			return "utilt"
		if vertical > 0:
			return "dtilt"
		if horizontal != 0:
			return "ftilt"
		return "jab"
	if vertical < 0:
		return "uair"
	if vertical > 0:
		return "dair"
	if horizontal != 0:
		var facing := -1.0 if player.sprite.flip_h else 1.0
		return "fair" if signf(horizontal) == facing else "bair"
	return "nair"

func _on_finished() -> void:
	finished = true
