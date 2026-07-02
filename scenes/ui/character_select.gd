extends Control

# add a character = drop its scene (characters/<name>.tscn) into the exported
# `characters` array. the button label is the scene's root node name.

@export var characters: Array[PackedScene] = []

@onready var grid: HBoxContainer = $VBoxContainer/Grid

func _ready() -> void:
	for scene in characters:
		if scene:
			grid.add_child(_make_button(scene))

func _make_button(scene: PackedScene) -> Button:
	var btn := Button.new()
	btn.text = scene.get_state().get_node_name(0)
	btn.custom_minimum_size = Vector2(140, 180)
	btn.pressed.connect(_on_pick.bind(scene))
	return btn

func _on_pick(scene: PackedScene) -> void:
	MatchConfig.p1_character = scene
	get_tree().change_scene_to_file("res://scenes/levels/level_01.tscn")
