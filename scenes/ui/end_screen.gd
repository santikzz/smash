extends CanvasLayer

func _ready() -> void:
	$Dim/VBoxContainer/RematchButton.pressed.connect(_rematch)
	$Dim/VBoxContainer/MenuButton.pressed.connect(_to_menu)
	GameManager.match_over.connect(_on_match_over)

func _on_match_over(winner: Node) -> void:
	$Dim/VBoxContainer/Result.text = ("%s WINS" % winner.name) if winner else "DRAW"
	visible = true
	get_tree().paused = true

func _rematch() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
