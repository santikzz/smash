extends Node2D

@export var stocks: int = 3

func _ready() -> void:
	GameManager.reset()
	for fighter in [$Player, $Player2]:
		GameManager.register(fighter, stocks)
