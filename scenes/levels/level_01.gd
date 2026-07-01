extends Node2D

@export var stocks: int = 3

func _ready() -> void:
	GameManager.reset()
	add_child(preload("res://scenes/ui/stock_hud.gd").new())
	var fighters := [$Player, $Player2]
	if MatchConfig.p1_stats:
		$Player.stats = MatchConfig.p1_stats
		$Player.apply_stats()
	var use_stocks: int = MatchConfig.stocks if MatchConfig.stocks > 0 else stocks
	for fighter in fighters:
		GameManager.register(fighter, use_stocks)
	$Camera2D.set_targets(fighters)
