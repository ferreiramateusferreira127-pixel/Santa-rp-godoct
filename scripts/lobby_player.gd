extends CharacterBody3D

@export var move_speed := 5.0
@export var sprint_speed := 7.0
@export var gravity_strength := 20.0
@export var look_sensitivity := 0.0032
@export var pitch_limit_degrees := 38.0
@export var base_fov_degrees := 72.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var player_camera: Camera3D = $CameraPivot/CameraArm/PlayerCamera
@onready var joystick: Control = get_node_or_null("../HUD/Overlay/Joystick") as Control

var _mouse_look := false
var _walk_phase := 0.0
var _torso_pivot: Node3D
var _left_arm_pivot: Node3D
var _right_arm_pivot: Node3D
var _left_leg_pivot: Node3D
var _right_leg_pivot: Node3D

func _ready() -> void:
	_configure_input_map()
	_build_avatar()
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
	_animate_avatar(delta)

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

func _build_avatar() -> void:
	var visuals := Node3D.new()
	visuals.name = "AvatarVisuals"
	add_child(visuals)

	var shirt := _make_material(Color(0.11, 0.34, 0.31))
	var pants := _make_material(Color(0.13, 0.18, 0.22))
	var skin := _make_material(Color(0.68, 0.43, 0.29))
	var hair := _make_material(Color(0.09, 0.075, 0.06))
	var shoes := _make_material(Color(0.88, 0.84, 0.73))
	var eye_material := _make_material(Color(0.035, 0.03, 0.025))

	_torso_pivot = Node3D.new()
	_torso_pivot.name = "Torso"
	_torso_pivot.position.y = 1.04
	visuals.add_child(_torso_pivot)
	_add_capsule(_torso_pivot, "Shirt", 0.31, 0.80, shirt, Vector3.ZERO)
	_add_capsule(visuals, "Neck", 0.085, 0.20, skin, Vector3(0.0, 1.49, 0.0))
	_add_sphere(visuals, "Head", 0.16, skin, Vector3(0.0, 1.66, 0.0))
	_add_sphere(visuals, "Hair", 0.165, hair, Vector3(0.0, 1.77, 0.012), Vector3(1.0, 0.50, 1.0))
	_add_sphere(visuals, "EarLeft", 0.045, skin, Vector3(-0.158, 1.65, 0.0))
	_add_sphere(visuals, "EarRight", 0.045, skin, Vector3(0.158, 1.65, 0.0))
	_add_sphere(visuals, "EyeLeft", 0.018, eye_material, Vector3(-0.055, 1.675, -0.146))
	_add_sphere(visuals, "EyeRight", 0.018, eye_material, Vector3(0.055, 1.675, -0.146))
	_add_sphere(visuals, "Nose", 0.025, skin, Vector3(0.0, 1.635, -0.165))
	_add_capsule(visuals, "Hips", 0.23, 0.38, pants, Vector3(0.0, 0.69, 0.0))

	_left_arm_pivot = _make_limb_pivot(visuals, "LeftArm", Vector3(-0.34, 1.30, 0.0))
	_add_capsule(_left_arm_pivot, "SleeveAndArm", 0.105, 0.59, shirt, Vector3(0.0, -0.25, 0.0))
	_add_sphere(_left_arm_pivot, "Hand", 0.075, skin, Vector3(0.0, -0.55, 0.0))
	_right_arm_pivot = _make_limb_pivot(visuals, "RightArm", Vector3(0.34, 1.30, 0.0))
	_add_capsule(_right_arm_pivot, "SleeveAndArm", 0.105, 0.59, shirt, Vector3(0.0, -0.25, 0.0))
	_add_sphere(_right_arm_pivot, "Hand", 0.075, skin, Vector3(0.0, -0.55, 0.0))

	_left_leg_pivot = _make_limb_pivot(visuals, "LeftLeg", Vector3(-0.16, 0.70, 0.0))
	_add_capsule(_left_leg_pivot, "Jeans", 0.125, 0.67, pants, Vector3(0.0, -0.29, 0.0))
	_add_box(_left_leg_pivot, "Sneaker", Vector3(0.23, 0.13, 0.34), shoes, Vector3(0.0, -0.62, -0.055))
	_right_leg_pivot = _make_limb_pivot(visuals, "RightLeg", Vector3(0.16, 0.70, 0.0))
	_add_capsule(_right_leg_pivot, "Jeans", 0.125, 0.67, pants, Vector3(0.0, -0.29, 0.0))
	_add_box(_right_leg_pivot, "Sneaker", Vector3(0.23, 0.13, 0.34), shoes, Vector3(0.0, -0.62, -0.055))

func _make_limb_pivot(parent: Node3D, node_name: String, at: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = at
	parent.add_child(pivot)
	return pivot

func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material

func _add_capsule(parent: Node3D, node_name: String, radius: float, height: float, material: Material, at: Vector3) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance

func _add_sphere(parent: Node3D, node_name: String, radius: float, material: Material, at: Vector3, shape_scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.scale = shape_scale
	parent.add_child(instance)
	return instance

func _add_box(parent: Node3D, node_name: String, dimensions: Vector3, material: Material, at: Vector3) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance

func _animate_avatar(delta: float) -> void:
	var flat_speed := Vector2(velocity.x, velocity.z).length()
	var walk_amount := clampf(flat_speed / move_speed, 0.0, 1.0)
	if walk_amount > 0.02:
		var sprinting := Input.is_key_pressed(KEY_SHIFT) or Input.is_action_pressed("sprint")
		_walk_phase = fposmod(_walk_phase + delta * (8.0 if not sprinting else 10.5), TAU)
		var swing := sin(_walk_phase) * 0.48 * walk_amount
		_left_leg_pivot.rotation.x = swing
		_right_leg_pivot.rotation.x = -swing
		_left_arm_pivot.rotation.x = -swing * 0.72
		_right_arm_pivot.rotation.x = swing * 0.72
		_torso_pivot.position.y = 1.04 + absf(sin(_walk_phase * 2.0)) * 0.025 * walk_amount
	else:
		_left_leg_pivot.rotation.x = move_toward(_left_leg_pivot.rotation.x, 0.0, delta * 4.0)
		_right_leg_pivot.rotation.x = move_toward(_right_leg_pivot.rotation.x, 0.0, delta * 4.0)
		_left_arm_pivot.rotation.x = move_toward(_left_arm_pivot.rotation.x, 0.0, delta * 4.0)
		_right_arm_pivot.rotation.x = move_toward(_right_arm_pivot.rotation.x, 0.0, delta * 4.0)
		_torso_pivot.position.y = move_toward(_torso_pivot.position.y, 1.04, delta * 0.1)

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
