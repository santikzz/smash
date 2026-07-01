extends CanvasLayer

func _ready() -> void:
	$Dim/VBoxContainer/ResumeButton.pressed.connect(_resume)
	$Dim/VBoxContainer/MenuButton.pressed.connect(_to_menu)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_set_paused(not get_tree().paused)

func _resume() -> void:
	_set_paused(false)

func _to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")

func _set_paused(p: bool) -> void:
	get_tree().paused = p
	visible = p
