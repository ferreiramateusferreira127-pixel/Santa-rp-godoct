extends CharacterBody3D

@export var move_speed := 5.0
@export var sprint_speed := 7.0
@export var gravity_strength := 20.0
@export var look_sensitivity := 0.0032
@export var pitch_limit_degrees := 55.0
@export var base_fov_degrees := 72.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var player_camera: Camera3D = $CameraPivot/PlayerCamera
@onready var joystick: Control = get_node_or_null("../HUD/Overlay/Joystick") as Control

var _mouse_look := false

func _ready() -> void:
	_configure_input_map()
	floor_snap_length = 0.25
	floor_max_angle = deg_to_rad(48.0)
	_update_camera_fov()
	get_viewport().size_changed.connect(_update_camera_fov)

## Em telas muito largas (celular deitado), limita o FOV horizontal ao equivalente de
## 16:9; assim postes e paredes não ficam visualmente inclinados nas bordas da tela.
func _update_camera_fov() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var aspect := viewport_size.x / maxf(viewport_size.y, 1.0)
	var half_base := tan(deg_to_rad(base_fov_degrees) * 0.5)
	var half_horizontal_cap := half_base * (16.0 / 9.0) / aspect
	player_camera.fov = rad_to_deg(2.0 * atan(minf(half_base, half_horizontal_cap)))

func _physics_process(delta: float) -> void:
	var movement := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if joystick != null and joystick.visible:
		var stick_value: Vector2 = joystick.get("value")
		if stick_value.length() > 0.12:
			movement = stick_value

	var local_direction := Vector3(movement.x, 0.0, movement.y)
	var world_direction := (global_transform.basis * local_direction).normalized()
	var target_speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) or Input.is_action_pressed("sprint") else move_speed
	velocity.x = world_direction.x * target_speed
	velocity.z = world_direction.z * target_speed

	if not is_on_floor():
		velocity.y -= gravity_strength * delta
	elif velocity.y < 0.0:
		velocity.y = -0.1
	move_and_slide()

	var turn_input := Input.get_action_strength("look_right") - Input.get_action_strength("look_left")
	var pitch_input := Input.get_action_strength("look_down") - Input.get_action_strength("look_up")
	rotate_y(turn_input * 1.8 * delta)
	camera_pivot.rotate_x(pitch_input * 1.5 * delta)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, deg_to_rad(-pitch_limit_degrees), deg_to_rad(pitch_limit_degrees))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		var viewport_width := get_viewport().get_visible_rect().size.x
		if event.position.x > viewport_width * 0.36:
			_apply_look(event.relative)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		_mouse_look = event.pressed
	elif event is InputEventMouseMotion and _mouse_look:
		_apply_look(event.relative)

func _apply_look(relative_motion: Vector2) -> void:
	rotate_y(-relative_motion.x * look_sensitivity)
	camera_pivot.rotate_x(-relative_motion.y * look_sensitivity)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, deg_to_rad(-pitch_limit_degrees), deg_to_rad(pitch_limit_degrees))

func _configure_input_map() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("look_up", KEY_UP)
	_add_key_action("look_down", KEY_DOWN)
	_add_key_action("look_left", KEY_LEFT)
	_add_key_action("look_right", KEY_RIGHT)
	if not InputMap.has_action("sprint"):
		InputMap.add_action("sprint")

func _add_key_action(action_name: StringName, key_code: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventKey and existing.physical_keycode == key_code:
			return
	var key_event := InputEventKey.new()
	key_event.physical_keycode = key_code
	InputMap.action_add_event(action_name, key_event)
