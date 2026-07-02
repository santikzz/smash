extends AnimatedSprite2D

func _ready() -> void:
	if sprite_frames == null or not sprite_frames.has_animation(animation) or sprite_frames.get_frame_count(animation) == 0:
		queue_free()
		return
	animation_finished.connect(queue_free)
	play()
