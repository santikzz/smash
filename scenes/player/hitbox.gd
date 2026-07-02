extends Area2D

const HIT_SPARK := preload("res://scenes/vfx/hit_spark.tscn")

@export var damage: float = 6.0
@export var knockback_base: float = 40.0
@export var knockback_scale: float = 6.0

var launch_angle: float = 45.0

@onready var shape: CollisionShape2D = $CollisionShape2D

var _already_hit: Array = []

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func configure(dmg: float, angle: float, kb_base: float, kb_scale: float) -> void:
	damage = dmg
	launch_angle = angle
	knockback_base = kb_base
	knockback_scale = kb_scale

func activate() -> void:
	_already_hit.clear()
	shape.disabled = false
	for area in get_overlapping_areas():
		_try_hit(area)

func deactivate() -> void:
	shape.disabled = true

func _on_area_entered(hurtbox: Area2D) -> void:
	_try_hit(hurtbox)

func _try_hit(hurtbox: Area2D) -> void:
	var target := hurtbox.get_parent()
	if target == owner or target in _already_hit:
		return
	if target.has_method("take_hit"):
		_already_hit.append(target)
		if target.take_hit(damage, global_position, launch_angle, knockback_base, knockback_scale):
			Vfx.spawn(HIT_SPARK, target.global_position)
			if owner.has_method("apply_hitlag"):
				owner.apply_hitlag(damage)
