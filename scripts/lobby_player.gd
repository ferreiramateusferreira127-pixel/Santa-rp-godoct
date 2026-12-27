extends CharacterBody3D

const AVATAR_SCENE: PackedScene = preload("res://assets/modelos/avatar_santa_rp_animated.glb")
const AVATAR_SCALE := 1.72
const AVATAR_FACING_YAW := PI * 0.5
const AVATAR_IDLE_POSE_TIME := 1.18
const WALK_ANIMATION_BASE_SPEED := 2.2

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
var _look_touch_ids: Dictionary = {}
var _avatar_animation: AnimationPlayer
var _interaction_locked := false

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
	if _interaction_locked:
		velocity = Vector3.ZERO
		move_and_slide()
		return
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
	_update_avatar_animation()

	var turn_input := Input.get_action_strength("look_right") - Input.get_action_strength("look_left")
	var pitch_input := Input.get_action_strength("look_down") - Input.get_action_strength("look_up")
	rotate_y(turn_input * 1.8 * delta)
	camera_pivot.rotate_x(pitch_input * 1.5 * delta)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, deg_to_rad(-pitch_limit_degrees), deg_to_rad(pitch_limit_degrees))

func set_interaction_locked(locked: bool) -> void:
	_interaction_locked = locked
	velocity = Vector3.ZERO

func set_activity_animation(active: bool) -> void:
	if _avatar_animation == null:
		return
	if active:
		_avatar_animation.play("walk")
		_avatar_animation.speed_scale = 1.35
	else:
		_update_avatar_animation()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			var viewport_width := get_viewport().get_visible_rect().size.x
			var starts_on_joystick := joystick != null and bool(joystick.call("_point_inside", event.position))
			if event.position.x > viewport_width * 0.36 and not starts_on_joystick:
				_look_touch_ids[event.index] = true
		else:
			_look_touch_ids.erase(event.index)
	elif event is InputEventScreenDrag and _look_touch_ids.has(event.index):
		_apply_look(event.relative)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		return
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		_mouse_look = event.pressed
	elif event is InputEventMouseMotion and _mouse_look:
		_apply_look(event.relative)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_mouse_look = false
		_look_touch_ids.clear()

func _apply_look(relative_motion: Vector2) -> void:
	if _interaction_locked:
		return
	rotate_y(-relative_motion.x * look_sensitivity)
	camera_pivot.rotate_x(-relative_motion.y * look_sensitivity)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, deg_to_rad(-pitch_limit_degrees), deg_to_rad(pitch_limit_degrees))

func _build_avatar() -> void:
	var visuals := AVATAR_SCENE.instantiate() as Node3D
	visuals.name = "AvatarVisuals"
	visuals.scale = Vector3.ONE * AVATAR_SCALE
	visuals.rotation.y = AVATAR_FACING_YAW
	add_child(visuals)

	var animation_players := visuals.find_children("*", "AnimationPlayer", true, false)
	if animation_players.is_empty():
		push_warning("O GLB do avatar não contém AnimationPlayer; o modelo ficará estático.")
		return
	_avatar_animation = animation_players[0] as AnimationPlayer
	if not _avatar_animation.has_animation("walk"):
		push_warning("O GLB do avatar não contém a animação walk.")
		_avatar_animation = null
		return

	var walk: Animation = _avatar_animation.get_animation("walk")
	walk.loop_mode = Animation.LOOP_LINEAR
	_avatar_animation.play("walk")
	_avatar_animation.seek(minf(AVATAR_IDLE_POSE_TIME, walk.length - 0.02), true)
	_avatar_animation.pause()

func _update_avatar_animation() -> void:
	if _avatar_animation == null:
		return
	var flat_speed := Vector2(velocity.x, velocity.z).length()
	if flat_speed > 0.18:
		if _avatar_animation.current_animation != "walk" or not _avatar_animation.is_playing():
			_avatar_animation.play("walk")
		var speed_ratio := clampf(flat_speed / move_speed, 0.75, 1.6)
		if Input.is_key_pressed(KEY_SHIFT) or Input.is_action_pressed("sprint"):
			speed_ratio *= sprint_speed / move_speed
		_avatar_animation.speed_scale = WALK_ANIMATION_BASE_SPEED * speed_ratio
	else:
		if _avatar_animation.current_animation != "walk":
			_avatar_animation.play("walk")
		_avatar_animation.speed_scale = 1.0
		var walk: Animation = _avatar_animation.get_animation("walk")
		_avatar_animation.seek(minf(AVATAR_IDLE_POSE_TIME, walk.length - 0.02), true)
		_avatar_animation.pause()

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
