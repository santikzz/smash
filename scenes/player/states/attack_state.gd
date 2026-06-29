extends PlayerState

# moveset data: hitbox position (pre-flip), launch angle in smash convention
# (0 = forward, 90 = straight up, -90 = down spike), and damage.
const ATTACKS := {
	"neutral": {"pos": Vector2(9, 14.0), "angle": 45.0, "damage": 6.0},
	"up": {"pos": Vector2(3, -4.0), "angle": 80.0, "damage": 7.0},
	"down": {"pos": Vector2(10, 24.0), "angle": 20.0, "damage": 5.0},
	"nair": {"pos": Vector2(9, 14.0), "angle": 45.0, "damage": 6.0},
	"uair": {"pos": Vector2(3, -4.0), "angle": 90.0, "damage": 7.0},
	"dair": {"pos": Vector2(4, 28.0), "angle": -90.0, "damage": 9.0},
}

var finished: bool = false

func enter() -> void:
	finished = false
	var grounded := player.is_on_floor()
	if grounded:
		player.velocity.x = 0
	var data: Dictionary = ATTACKS[_pick_attack(grounded)]
	player.aim_hitbox(data.pos)
	player.hitbox.configure(data.damage, data.angle)
	player.sprite.play("attack")
	player.hitbox.activate()
	player.sprite.animation_finished.connect(_on_finished, CONNECT_ONE_SHOT)

func physics_update(_delta: float) -> void:
	if not finished:
		return
	player.hitbox.deactivate()
	if not player.is_on_floor():
		state_machine.transition_to("fall")
		return
	if player.input.get_move_axis():
		state_machine.transition_to("run")
		return
	state_machine.transition_to("idle")

func _pick_attack(grounded: bool) -> String:
	var vertical: float = player.input.get_vertical_axis()
	if vertical < 0:
		return "up" if grounded else "uair"
	if vertical > 0:
		return "down" if grounded else "dair"
	return "neutral" if grounded else "nair"

func _on_finished() -> void:
	finished = true
