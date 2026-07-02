extends Node2D

@export var stocks: int = 3

func _ready() -> void:
	GameManager.reset()
	add_child(preload("res://scenes/ui/stock_hud.gd").new())
	var p1: CharacterBody2D = $Player
	if MatchConfig.p1_character:
		p1 = _swap_fighter(p1, MatchConfig.p1_character)
	var fighters := [p1, $Player2]
	var use_stocks: int = MatchConfig.stocks if MatchConfig.stocks > 0 else stocks
	for fighter in fighters:
		GameManager.register(fighter, use_stocks)
	$Camera2D.set_targets(fighters)

func _swap_fighter(placeholder: CharacterBody2D, scene: PackedScene) -> CharacterBody2D:
	var fighter: CharacterBody2D = scene.instantiate()
	fighter.position = placeholder.position
	fighter.input_source = placeholder.input_source
	placeholder.queue_free()
	add_child(fighter)
	return fighter
