extends Node2D

@export var stocks: int = 3

func _ready() -> void:
	GameManager.reset()
	add_child(preload("res://scenes/ui/stock_hud.gd").new())
	var fighters := [$Player, $Player2]
	for fighter in fighters:
		GameManager.register(fighter, stocks)
	$Camera2D.set_targets(fighters)
