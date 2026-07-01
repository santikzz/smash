class_name MoveData
extends Resource

# one attack. angle in smash convention: 0 = forward/away, 90 = up, -90 = down.
# hitbox_pos is in the facing-right frame; negative x = behind (back air).

@export var animation: String = "attack"
@export var hitbox_pos: Vector2 = Vector2.ZERO
@export var damage: float = 6.0
@export var angle: float = 45.0
@export var kb_base: float = 40.0
@export var kb_scale: float = 6.0
