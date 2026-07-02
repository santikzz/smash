extends Node

func spawn(scene: PackedScene, at: Vector2) -> void:
	if scene == null:
		return
	var fx := scene.instantiate()
	get_tree().current_scene.add_child(fx)
	fx.global_position = at
