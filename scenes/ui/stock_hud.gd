extends CanvasLayer

var _labels: Dictionary = {}
var _container: HBoxContainer

func _ready() -> void:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 8)
	add_child(margin)
	_container = HBoxContainer.new()
	_container.add_theme_constant_override("separation", 32)
	margin.add_child(_container)
	GameManager.stocks_changed.connect(_on_stocks_changed)

func _on_stocks_changed(fighter: Node, stocks: int) -> void:
	if not _labels.has(fighter):
		var label := Label.new()
		_container.add_child(label)
		_labels[fighter] = label
	_labels[fighter].text = "%s  x%d" % [fighter.name, stocks]
