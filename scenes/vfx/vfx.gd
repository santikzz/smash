extends Node

# autoload. spawns a one-shot vfx scene at a world position, parented to the
# running scene (not a fighter, which freezes on hitlag and hides on ko).

func spawn(scene: PackedScene, at: Vector2) -> void:
	if scene == null:
		return
	var fx := scene.instantiate()
	get_tree().current_scene.add_child(fx)
	fx.global_position = at
