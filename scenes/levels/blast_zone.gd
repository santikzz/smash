extends Area2D

const KO_BLAST := preload("res://scenes/vfx/ko_blast.tscn")

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body.has_method("ko"):
		Vfx.spawn(KO_BLAST, body.global_position)
		body.ko()
