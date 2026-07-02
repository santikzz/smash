class_name FighterInput
extends RefCounted

func get_move_axis() -> float:
	return 0.0

func get_vertical_axis() -> float:
	return 0.0

func is_jump_pressed() -> bool:
	return false

func is_attack_pressed() -> bool:
	return false

func is_special_pressed() -> bool:
	return false

func is_dodge_pressed() -> bool:
	return false
