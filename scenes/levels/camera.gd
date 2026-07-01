@tool
extends Camera2D

@export var margin: Vector2 = Vector2(220, 160)
@export var min_zoom: float = 1.2
@export var max_zoom: float = 2.2
@export var smooth_speed: float = 6.0
@export var deadzone: Vector2 = Vector2(48, 40)
@export var world_bounds: Rect2 = Rect2(200, 80, 960, 700):
	set(value):
		world_bounds = value
		queue_redraw()

var _targets: Array[Node2D] = []

func set_targets(targets: Array) -> void:
	_targets.clear()
	for t in targets:
		if t is Node2D:
			_targets.append(t)

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var active := _active_targets()
	if active.is_empty():
		return
	var min_p: Vector2 = active[0].global_position
	var max_p: Vector2 = min_p
	for t in active:
		min_p = min_p.min(t.global_position)
		max_p = max_p.max(t.global_position)
	var center := (min_p + max_p) * 0.5
	var span := (max_p - min_p) + margin * 2.0
	var view := get_viewport_rect().size
	var target_zoom := clampf(minf(view.x / span.x, view.y / span.y), min_zoom, max_zoom)
	if _has_bounds():
		target_zoom = maxf(target_zoom, maxf(view.x / world_bounds.size.x, view.y / world_bounds.size.y))
	var weight := 1.0 - exp(-smooth_speed * delta)
	zoom = zoom.lerp(Vector2(target_zoom, target_zoom), weight)
	global_position = global_position.lerp(_deadzoned(center), weight)
	_clamp_to_bounds()

func _deadzoned(center: Vector2) -> Vector2:
	var chase := center - global_position
	chase.x = _past_deadzone(chase.x, deadzone.x)
	chase.y = _past_deadzone(chase.y, deadzone.y)
	return global_position + chase

func _past_deadzone(v: float, d: float) -> float:
	if absf(v) <= d:
		return 0.0
	return v - d * signf(v)

func _clamp_to_bounds() -> void:
	if not _has_bounds():
		return
	var half := get_viewport_rect().size * 0.5 / zoom
	var mid := world_bounds.get_center()
	global_position.x = _clamp_axis(global_position.x, world_bounds.position.x + half.x, world_bounds.end.x - half.x, mid.x)
	global_position.y = _clamp_axis(global_position.y, world_bounds.position.y + half.y, world_bounds.end.y - half.y, mid.y)

func _clamp_axis(v: float, lo: float, hi: float, mid: float) -> float:
	if lo > hi:
		return mid
	return clampf(v, lo, hi)

func _has_bounds() -> bool:
	return world_bounds.size.x > 0.0 and world_bounds.size.y > 0.0

func _draw() -> void:
	if not Engine.is_editor_hint() or not _has_bounds():
		return
	draw_rect(Rect2(to_local(world_bounds.position), world_bounds.size), Color(1.0, 0.35, 0.35), false, 3.0)

func _active_targets() -> Array[Node2D]:
	var active: Array[Node2D] = []
	for t in _targets:
		if is_instance_valid(t) and t.visible:
			active.append(t)
	return active
