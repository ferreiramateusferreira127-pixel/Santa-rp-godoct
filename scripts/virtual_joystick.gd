extends Control

var value: Vector2 = Vector2.ZERO
var _touch_index := -1
var _active := false
var _knob_offset := Vector2.ZERO

const BASE_COLOR := Color(0.025, 0.055, 0.075, 0.48)
const BASE_RING := Color(0.84, 0.91, 0.88, 0.66)
const KNOB_COLOR := Color(0.91, 0.94, 0.89, 0.76)
const KNOB_RING := Color(0.12, 0.25, 0.23, 0.78)
const DIRECTION_HINT := Color(0.92, 0.96, 0.90, 0.68)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_active = true
			_update_stick(_local_pointer(event.position))
			accept_event()
		elif not event.pressed and event.index == _touch_index:
			_release_stick()
			accept_event()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update_stick(_local_pointer(event.position))
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_active = true
			_update_stick(_local_pointer(event.position))
		else:
			_release_stick()
		accept_event()
	elif event is InputEventMouseMotion and _active and _touch_index == -1:
		_update_stick(_local_pointer(event.position))
		accept_event()

func _local_pointer(viewport_position: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * viewport_position

func _update_stick(pointer: Vector2) -> void:
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.38
	var delta: Vector2 = pointer - center
	if delta.length() > radius:
		delta = delta.normalized() * radius
	_knob_offset = delta
	value = delta / radius
	if value.length() < 0.08:
		value = Vector2.ZERO
	queue_redraw()

func _release_stick() -> void:
	_touch_index = -1
	_active = false
	_knob_offset = Vector2.ZERO
	value = Vector2.ZERO
	queue_redraw()

func _draw() -> void:
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.38
	draw_circle(center, radius, BASE_COLOR)
	draw_arc(center, radius, 0.0, TAU, 56, BASE_RING, 2.0, true)
	for direction in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		_draw_direction_hint(center, direction, radius * 0.72)
	draw_circle(center + _knob_offset, radius * 0.39, KNOB_COLOR)
	draw_arc(center + _knob_offset, radius * 0.39, 0.0, TAU, 48, KNOB_RING, 2.0, true)

func _draw_direction_hint(center: Vector2, direction: Vector2, distance: float) -> void:
	var tip := center + direction * distance
	var side := Vector2(-direction.y, direction.x)
	var tail := tip - direction * 7.0
	draw_line(tail, tip, DIRECTION_HINT, 2.0, true)
	draw_line(tip, tip - direction * 5.0 + side * 4.0, DIRECTION_HINT, 2.0, true)
	draw_line(tip, tip - direction * 5.0 - side * 4.0, DIRECTION_HINT, 2.0, true)
