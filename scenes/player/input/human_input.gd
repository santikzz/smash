class_name HumanInput
extends FighterInput

func get_move_axis() -> float:
	return Input.get_axis("move_left", "move_right")

func get_vertical_axis() -> float:
	return Input.get_axis("aim_up", "aim_down")

func is_jump_pressed() -> bool:
	return Input.is_action_just_pressed("jump")

func is_attack_pressed() -> bool:
	return Input.is_action_just_pressed("attack")
