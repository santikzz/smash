extends PlayerState

# shared moveset, same for every character. pos is the hitbox offset in the
# facing-right frame (negative x = behind, used by bair). angle is smash
# convention: 0 = away, 90 = up, -90 = spike.
const ATTACKS := {
	"jab":   { "pos": Vector2(9, 14),   "damage": 6.0, "angle": 45.0,  "kb_base": 40.0, "kb_scale": 6.0 },
	"ftilt": { "pos": Vector2(12, 8),   "damage": 8.0, "angle": 30.0,  "kb_base": 50.0, "kb_scale": 6.5 },
	"utilt": { "pos": Vector2(3, -4),   "damage": 7.0, "angle": 80.0,  "kb_base": 40.0, "kb_scale": 6.0 },
	"dtilt": { "pos": Vector2(10, 24),  "damage": 5.0, "angle": 20.0,  "kb_base": 40.0, "kb_scale": 6.0 },
	"nair":  { "pos": Vector2(9, 14),   "damage": 6.0, "angle": 45.0,  "kb_base": 40.0, "kb_scale": 6.0 },
	"fair":  { "pos": Vector2(11, 8),   "damage": 7.0, "angle": 40.0,  "kb_base": 48.0, "kb_scale": 6.5 },
	"bair":  { "pos": Vector2(-11, 8),  "damage": 8.0, "angle": 35.0,  "kb_base": 55.0, "kb_scale": 7.0 },
	"uair":  { "pos": Vector2(3, -4),   "damage": 7.0, "angle": 90.0,  "kb_base": 40.0, "kb_scale": 6.0 },
	"dair":  { "pos": Vector2(4, 28),   "damage": 9.0, "angle": -90.0, "kb_base": 40.0, "kb_scale": 6.0 },
}

# hitbox is live only on these animation frames — windup before, recovery after.
# per-move override with an "active" Vector2i in ATTACKS; clamped to the anim's
# real frame count so short/placeholder anims still land a hit.
const DEFAULT_ACTIVE := Vector2i(1, 2)

var finished: bool = false
var _hitbox_on: bool = false
var _active_from: int = 0
var _active_to: int = 0

func enter() -> void:
	finished = false
	_hitbox_on = false
	var grounded := player.is_on_floor()
	if grounded:
		player.velocity.x = 0
	var move: Dictionary = ATTACKS[_pick_key(grounded)]
	player.aim_hitbox(move.pos)
	player.hitbox.configure(move.damage, move.angle, move.kb_base, move.kb_scale)
	var last := player.sprite.sprite_frames.get_frame_count("attack") - 1
	var window: Vector2i = move.get("active", DEFAULT_ACTIVE)
	_active_from = mini(window.x, last)
	_active_to = mini(window.y, last)
	player.hitbox.deactivate()
	player.sprite.play("attack")
	player.sprite.frame = 0
	player.sprite.animation_finished.connect(_on_finished, CONNECT_ONE_SHOT)

func physics_update(_delta: float) -> void:
	if not finished:
		var f := player.sprite.frame
		_set_hitbox(f >= _active_from and f <= _active_to)
		return
	_set_hitbox(false)
	if not player.is_on_floor():
		state_machine.transition_to("fall")
		return
	if player.input.get_move_axis():
		state_machine.transition_to("run")
		return
	state_machine.transition_to("idle")

# edge-triggered so activate() (which clears the per-swing hit list) fires once
# at the window start, not every frame — keeps it one hit per swing.
func _set_hitbox(on: bool) -> void:
	if on == _hitbox_on:
		return
	_hitbox_on = on
	if on:
		player.hitbox.activate()
	else:
		player.hitbox.deactivate()

func _pick_key(grounded: bool) -> String:
	var vertical: float = player.input.get_vertical_axis()
	var horizontal: float = player.input.get_move_axis()
	if grounded:
		if vertical < 0:
			return "utilt"
		if vertical > 0:
			return "dtilt"
		if horizontal != 0:
			return "ftilt"
		return "jab"
	if vertical < 0:
		return "uair"
	if vertical > 0:
		return "dair"
	if horizontal != 0:
		var facing := -1.0 if player.sprite.flip_h else 1.0
		return "fair" if signf(horizontal) == facing else "bair"
	return "nair"

func _on_finished() -> void:
	finished = true
