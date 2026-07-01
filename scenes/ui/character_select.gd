extends Control

# add a character = drop its .tres into the exported `characters` array. no code.

@export var characters: Array[FighterStats] = []

@onready var grid: HBoxContainer = $VBoxContainer/Grid

func _ready() -> void:
	for stats in characters:
		grid.add_child(_make_button(stats))

func _make_button(stats: FighterStats) -> Button:
	var btn := Button.new()
	btn.text = stats.display_name
	btn.custom_minimum_size = Vector2(140, 180)
	if stats.icon:
		btn.icon = stats.icon
	btn.pressed.connect(_on_pick.bind(stats))
	return btn

func _on_pick(stats: FighterStats) -> void:
	MatchConfig.p1_stats = stats
	get_tree().change_scene_to_file("res://scenes/levels/level_01.tscn")
