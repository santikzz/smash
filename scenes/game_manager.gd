extends Node

signal match_over(winner: Node)
signal stocks_changed(fighter: Node, stocks: int)

var _stocks: Dictionary = {}
var _spawns: Dictionary = {}

func reset() -> void:
	_stocks.clear()
	_spawns.clear()

func register(fighter: Node, stocks: int) -> void:
	_stocks[fighter] = stocks
	_spawns[fighter] = fighter.global_position
	stocks_changed.emit(fighter, stocks)

func on_ko(fighter: Node) -> void:
	if not _stocks.has(fighter):
		return
	_stocks[fighter] -= 1
	stocks_changed.emit(fighter, _stocks[fighter])
	print(fighter.name, " KO  stocks left: ", _stocks[fighter])
	if _stocks[fighter] > 0:
		fighter.respawn(_spawns[fighter])
		return
	fighter.eliminate()
	_check_winner()

func _check_winner() -> void:
	var alive: Array = []
	for fighter in _stocks:
		if _stocks[fighter] > 0:
			alive.append(fighter)
	if alive.size() > 1:
		return
	var winner: Node = alive[0] if alive.size() == 1 else null
	print("match over  winner: ", winner.name if winner else "draw")
	match_over.emit(winner)
