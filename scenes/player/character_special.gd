class_name CharacterSpecial
extends Resource

func execute(_player: Node, _dir: String) -> bool:
	return false

func melee(player: Node, pos: Vector2, damage: float, angle: float, kb_base: float, kb_scale: float) -> void:
	player.aim_hitbox(pos)
	player.hitbox.configure(damage, angle, kb_base, kb_scale)
	player.sprite.play("attack")
	player.hitbox.activate()
