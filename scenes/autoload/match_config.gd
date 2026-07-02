extends Node

# carries the char-select choice into the level. set by character_select,
# read by level_01. stocks 0 = use the level's own default.

var p1_character: PackedScene = null
var stocks: int = 0

func reset() -> void:
	p1_character = null
	stocks = 0
