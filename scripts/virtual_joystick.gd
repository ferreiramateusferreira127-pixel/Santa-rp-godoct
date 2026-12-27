extends Control

var value: Vector2 = Vector2.ZERO
var _touch_index := -1
var _mouse_active := false
var _active := false
var _knob_offset := Vector2.ZERO
var _captured_touches: Dictionary = {}

const BASE_COLOR := Color(0.025, 0.055, 0.075, 0.48)
const BASE_RING := Color(0.84, 0.91, 0.88, 0.66)
const KNOB_COLOR := Color(0.91, 0.94, 0.89, 0.76)
const KNOB_RING := Color(0.12, 0.25, 0.23, 0.78)
const DIRECTION_HINT := Color(0.92, 0.96, 0.90, 0.68)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

## A captura acontece em _input (antes do roteamento GUI), então o dedo dono continua
## controlando o joystick mesmo depois de sair da área visível do botão.
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		if _captured_touches.has(event.index):
			if event.index == _touch_index:
				_update_stick(_local_pointer(event.position))
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _point_inside(event.position) and not _active:
			_mouse_active = true
			_active = true
			_update_stick(_local_pointer(event.position))
			get_viewport().set_input_as_handled()
		elif not event.pressed and _mouse_active:
			_mouse_active = false
			_release_stick()
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _mouse_active:
		_update_stick(_local_pointer(event.position))
		get_viewport().set_input_as_handled()

func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if not _point_inside(event.position):
			return
		_captured_touches[event.index] = true
		if _touch_index == -1 and not _mouse_active:
			_touch_index = event.index
			_active = true
			_update_stick(_local_pointer(event.position))
		get_viewport().set_input_as_handled()
		return

	if _captured_touches.has(event.index):
		_captured_touches.erase(event.index)
		if event.index == _touch_index:
			_touch_index = -1
			_release_stick()
		get_viewport().set_input_as_handled()

func _point_inside(viewport_position: Vector2) -> bool:
	var local := _local_pointer(viewport_position)
	return Rect2(Vector2.ZERO, size).has_point(local)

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
	_active = false
	_mouse_active = false
	_knob_offset = Vector2.ZERO
	value = Vector2.ZERO
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_PREDELETE:
		_touch_index = -1
		_mouse_active = false
		_active = false
		_captured_touches.clear()
		_knob_offset = Vector2.ZERO
		value = Vector2.ZERO
		if is_inside_tree():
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
