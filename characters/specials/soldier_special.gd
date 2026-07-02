class_name SoldierSpecial
extends CharacterSpecial

const FIREBALL := preload("res://scenes/projectiles/fireball.tscn")

func execute(player: Node, dir: String) -> bool:
	match dir:
		"neutral", "side":
			_shoot(player)
			return true
		"up":
			player.velocity = Vector2(player.velocity.x, player.jump_velocity * 1.4)
			return true
		"down":
			melee(player, Vector2(8, 20), 10.0, -80.0, 45.0, 6.5)
			return true
		_:
			return false

func _shoot(player: Node) -> void:
	var facing := -1.0 if player.sprite.flip_h else 1.0
	var ball := FIREBALL.instantiate()
	player.get_parent().add_child(ball)
	ball.global_position = player.global_position
	ball.launch(facing, player)
	player.sprite.play("attack")
