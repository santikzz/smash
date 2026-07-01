extends CharacterBody2D

enum InputSource { HUMAN, DUMMY }

const HITSTUN_BASE: float = 0.24
const HITSTUN_PER_PERCENT: float = 0.006
const HITLAG_BASE: float = 0.05
const HITLAG_PER_DAMAGE: float = 0.008
const INVULN_BLINK: float = 0.08
const INVULN_GRACE: float = 0.5

@export var speed: float = 150.0
@export var jump_velocity: float = -300.0
@export var max_jumps: int = 2
@export var invuln_duration: float = 2.5
@export var input_source: InputSource = InputSource.HUMAN
@export var stats: FighterStats
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var state_machine: StateMachine = $StateMachine
@onready var hitbox: Area2D = $Hitbox
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var percent_label: Label = $PercentLabel

var input: FighterInput
var jumps_left: int = 0
var weight: float = 100.0
var _hitbox_pos: Vector2
var damage_percent: float = 0.0
var hitstun: float = 0.0
var hitlag: float = 0.0
var _invuln_time: float = 0.0
var _ko_locked: bool = false

func _ready() -> void:
	input = _make_input()
	_hitbox_pos = hitbox_shape.position
	apply_stats()
	_update_percent_label()
	state_machine.setup(self)

func apply_stats() -> void:
	if stats == null:
		return
	speed = stats.speed
	jump_velocity = stats.jump_velocity
	max_jumps = stats.max_jumps
	weight = stats.weight
	sprite.modulate = stats.tint
	if stats.frames:
		sprite.sprite_frames = stats.frames

func _physics_process(delta: float) -> void:
	if hitlag > 0.0:
		hitlag -= delta
		if hitlag <= 0.0:
			sprite.speed_scale = 1.0
		return
	if is_on_floor():
		jumps_left = max_jumps
	apply_gravity(delta)
	_tick_invuln(delta)
	state_machine.physics_update(delta)
	move_and_slide()

func _tick_invuln(delta: float) -> void:
	if _invuln_time <= 0.0:
		return
	var acting := absf(input.get_move_axis()) > 0.0 or input.is_jump_pressed() or input.is_attack_pressed()
	if acting and _invuln_time <= invuln_duration - INVULN_GRACE:
		_end_invuln()
		return
	_invuln_time -= delta
	if _invuln_time <= 0.0:
		_end_invuln()
		return
	sprite.visible = fmod(_invuln_time, INVULN_BLINK * 2.0) < INVULN_BLINK

func _end_invuln() -> void:
	_invuln_time = 0.0
	sprite.visible = true
	
func jump() -> void:
	velocity.y = jump_velocity
	jumps_left -= 1

func can_jump() -> bool:
	return jumps_left > 0

func apply_gravity(delta: float) -> void:
	if is_on_floor():
		return
	velocity += get_gravity() * delta

func face(facing_left: bool) -> void:
	sprite.flip_h = facing_left
	_orient_hitbox()

func aim_hitbox(pos: Vector2) -> void:
	_hitbox_pos = pos
	_orient_hitbox()

func _orient_hitbox() -> void:
	var facing := -1.0 if sprite.flip_h else 1.0
	hitbox_shape.position = Vector2(_hitbox_pos.x * facing, _hitbox_pos.y)

func _make_input() -> FighterInput:
	match input_source:
		InputSource.HUMAN:
			return HumanInput.new()
		_:
			return FighterInput.new()

func take_hit(amount: float, from: Vector2, angle_deg: float, kb_base: float, kb_scale: float) -> bool:
	if _invuln_time > 0.0:
		return false
	damage_percent += amount
	var power := (kb_base + damage_percent * kb_scale) * (100.0 / weight)
	var side := signf(global_position.x - from.x)
	if side == 0.0:
		side = -1.0 if sprite.flip_h else 1.0
	var rad := deg_to_rad(angle_deg)
	velocity = Vector2(cos(rad) * side, -sin(rad)) * power
	hitstun = HITSTUN_BASE + damage_percent * HITSTUN_PER_PERCENT
	apply_hitlag(amount)
	_update_percent_label()
	state_machine.transition_to("hurt")
	return true

func apply_hitlag(amount: float) -> void:
	hitlag = HITLAG_BASE + amount * HITLAG_PER_DAMAGE
	sprite.speed_scale = 0.0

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
	_invuln_time = invuln_duration
	_update_percent_label()
	state_machine.transition_to("fall")

func eliminate() -> void:
	visible = false
	hitbox.deactivate()
	set_physics_process(false)
	$CollisionShape2D.set_deferred("disabled", true)
