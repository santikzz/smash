extends CharacterBody2D

enum InputSource { HUMAN, DUMMY }

const HITSTUN_BASE: float = 0.24
const HITSTUN_PER_PERCENT: float = 0.006

@export var speed: float = 150.0
@export var jump_velocity: float = -250.0
@export var input_source: InputSource = InputSource.HUMAN

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var state_machine: StateMachine = $StateMachine
@onready var hitbox: Area2D = $Hitbox
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var percent_label: Label = $PercentLabel

var input: FighterInput
var _hitbox_offset: float
var damage_percent: float = 0.0
var hitstun: float = 0.0
var _ko_locked: bool = false

func _ready() -> void:
	input = _make_input()
	_hitbox_offset = absf(hitbox_shape.position.x)
	_update_percent_label()
	state_machine.setup(self)

func _physics_process(delta: float) -> void:	
	apply_gravity(delta)
	state_machine.physics_update(delta)
	move_and_slide()
	
func apply_gravity(delta: float) -> void:
	if is_on_floor():
		return
	velocity += get_gravity() * delta

func face(facing_left: bool) -> void:
	sprite.flip_h = facing_left
	hitbox_shape.position.x = -_hitbox_offset if facing_left else _hitbox_offset

func aim_hitbox(pos: Vector2) -> void:
	_hitbox_offset = absf(pos.x)
	hitbox_shape.position = Vector2(-_hitbox_offset if sprite.flip_h else _hitbox_offset, pos.y)

func _make_input() -> FighterInput:
	match input_source:
		InputSource.HUMAN:
			return HumanInput.new()
		_:
			return FighterInput.new()

func take_hit(amount: float, from: Vector2, angle_deg: float, kb_base: float, kb_scale: float) -> void:
	damage_percent += amount
	var power := kb_base + damage_percent * kb_scale
	var side := signf(global_position.x - from.x)
	if side == 0.0:
		side = -1.0 if sprite.flip_h else 1.0
	var rad := deg_to_rad(angle_deg)
	velocity = Vector2(cos(rad) * side, -sin(rad)) * power
	hitstun = HITSTUN_BASE + damage_percent * HITSTUN_PER_PERCENT
	_update_percent_label()
	state_machine.transition_to("hurt")

func _update_percent_label() -> void:
	percent_label.text = str(int(round(damage_percent))) + "%"
	var t := clampf(damage_percent / 150.0, 0.0, 1.0)
	percent_label.add_theme_color_override("font_color", Color.WHITE.lerp(Color.RED, t))

func ko() -> void:
	if _ko_locked:
		return
	_ko_locked = true
	GameManager.on_ko(self)

func respawn(spawn_position: Vector2) -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	hitstun = 0.0
	damage_percent = 0.0
	_ko_locked = false
	_update_percent_label()
	state_machine.transition_to("fall")

func eliminate() -> void:
	visible = false
	hitbox.deactivate()
	set_physics_process(false)
	$CollisionShape2D.set_deferred("disabled", true)
