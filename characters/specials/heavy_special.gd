class_name HeavySpecial
extends CharacterSpecial

func execute(player: Node, dir: String) -> bool:
	var facing := -1.0 if player.sprite.flip_h else 1.0
	match dir:
		"neutral":
			melee(player, Vector2(16, 6), 16.0, 30.0, 60.0, 8.0)
			return true
		"side":
			player.velocity.x = facing * player.speed * 2.5
			melee(player, Vector2(18, 6), 14.0, 18.0, 65.0, 8.5)
			return true
		"up":
			player.velocity = Vector2(player.velocity.x, player.jump_velocity * 1.3)
			melee(player, Vector2(6, -8), 13.0, 90.0, 55.0, 8.0)
			return true
		"down":
			player.velocity = Vector2(0, 420)
			melee(player, Vector2(8, 20), 15.0, -80.0, 50.0, 7.0)
			return true
		_:
			return false
