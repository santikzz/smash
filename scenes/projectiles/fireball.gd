extends Area2D

@export var speed: float = 320.0
@export var damage: float = 6.0
@export var launch_angle: float = 20.0
@export var kb_base: float = 30.0
@export var kb_scale: float = 5.0
@export var lifetime: float = 2.0

var _dir: float = 1.0
var _shooter: Node = null

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	get_tree().create_timer(lifetime).timeout.connect(queue_free)

func launch(facing: float, shooter: Node) -> void:
	_dir = -1.0 if facing < 0.0 else 1.0
	_shooter = shooter
	if has_node("Sprite"):
		$Sprite.flip_h = _dir < 0.0

func _physics_process(delta: float) -> void:
	position.x += _dir * speed * delta

func _on_area_entered(hurtbox: Area2D) -> void:
	var target := hurtbox.get_parent()
	if target == null or target == _shooter or not target.has_method("take_hit"):
		return
	target.take_hit(damage, global_position, launch_angle, kb_base, kb_scale)
	queue_free()
